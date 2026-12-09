%% violin_demog.m
% Read FIM data from an Excel workbook and create styled violin plots.
%
% Expected Excel columns:
%   Admission_FIM_MOTOR SUBTOTAL
%   Discharge_FIM_Motor_subscore
%
% Change fileName below if the workbook is stored elsewhere. If the file is
% not found, a file-selection dialog is opened.

clear;
close all;
clc;

fileName = fullfile('data', 'Participant_Demographics.xlsx');

% List subject IDs or row numbers to exclude from the analysis
outlier_subjects = [26];

if ~isfile(fileName)
    [selectedFile, selectedPath] = uigetfile('*.xlsx', ...
        'Select the demographic and clinical Excel file');
    if isequal(selectedFile, 0)
        error('No Excel file was selected.');
    end
    fileName = fullfile(selectedPath, selectedFile);
end

% Preserve the workbook headers so names such as Admission_FIM_MOTOR SUBTOTAL
% are used as-is.
demog = readtable(fileName, 'VariableNamingRule', 'preserve');

% Exclude outlier subjects if specified
if ~isempty(outlier_subjects)
    subjectCols = {'Subject', 'Subject_ID', 'ID', 'Participant', 'Participant_ID', 'SubjectID', 'ParticipantID'};
    matchIdx = find(ismember(subjectCols, demog.Properties.VariableNames), 1);
    
    if ~isempty(matchIdx)
        % Match against subject ID column.
        idCol = subjectCols{matchIdx};
        idValues = string(demog.(idCol));
        idNumbers = str2double(regexprep(idValues, '\D', ''));
        if ~any(isnan(idNumbers))
            % Subject IDs carry a numeric suffix (e.g. 'S26').
            demog(ismember(idNumbers, outlier_subjects), :) = [];
        elseif iscell(demog.(idCol))
            % Fallback: exact string match (e.g. 'S26').
            demog(ismember(idValues, string(outlier_subjects)), :) = [];
        else
            % Fallback: numeric ID column.
            demog(ismember(demog.(idCol), outlier_subjects), :) = [];
        end
    else
        % Fallback: treat as 1-based row indices if no ID column is found
        validIndices = outlier_subjects(outlier_subjects > 0 & outlier_subjects <= height(demog));
        demog(validIndices, :) = [];
    end
end

requiredColumns = {'Admission_FIM_MOTOR SUBTOTAL', 'Discharge_FIM_Motor_subscore'};
missingColumns = requiredColumns(~ismember(requiredColumns, demog.Properties.VariableNames));
if ~isempty(missingColumns)
    error('The Excel file is missing column(s): %s', strjoin(missingColumns, ', '));
end

fimAdmission = numericColumn(demog.('Admission_FIM_MOTOR SUBTOTAL'));
fimDischarge = numericColumn(demog.('Discharge_FIM_Motor_subscore'));

% Keep paired observations for the comparison and effectiveness calculation.
pairedRows = isfinite(fimAdmission) & isfinite(fimDischarge);
fimAdmission = fimAdmission(pairedRows);
fimDischarge = fimDischarge(pairedRows);
if isempty(fimAdmission)
    error('No paired finite FIM admission/discharge observations were found.');
end

fimEffectiveness = (fimDischarge - fimAdmission) ./ (91 - fimAdmission);
fimEffectiveness = fimEffectiveness(isfinite(fimEffectiveness));
if isempty(fimEffectiveness)
    error('No finite FIM effectiveness observations were found.');
end

rng(7, 'twister');

% Figure 1: admission versus discharge FIM scores.
f1 = figure(1);
f1.Position = [100 100 560 420];
set(f1, 'Color', 'white', 'Name', 'FIM-motor Score Comparison');

ax1 = axes('Parent', f1, 'Color', 'white', 'Position', [0.18, 0.15, 0.75, 0.78]);
grid(ax1, 'off');
hold(ax1, 'on');
plotViolin(ax1, fimAdmission, 1, [0.90, 0.43, 0.39]); % soft coral
plotViolin(ax1, fimDischarge, 2, [0.32, 0.70, 0.86]); % sky blue
hold(ax1, 'off');

xlim(ax1, [0.5, 2.5]);
xticks(ax1, [1, 2]);
xticklabels(ax1, {'Admission', 'Discharge'});
ylabel(ax1, 'FIM-motor score', 'FontWeight', 'bold', 'Color', 'black');
set(ax1, 'FontWeight', 'bold', 'FontSize', 11, 'XColor', 'black', ...
    'YColor', 'black', 'Box', 'off', 'LineWidth', 1.2, 'TickDir', 'out');

% Figure 2: FIM effectiveness.
f2 = figure(2);
f2.Position = [100 100 280 420];
set(f2, 'Color', 'white', 'Name', 'FIM effectiveness');

ax2 = axes('Parent', f2, 'Color', 'white', 'Position', [0.30, 0.15, 0.62, 0.78]);
grid(ax2, 'off');
hold(ax2, 'on');
plotViolin(ax2, fimEffectiveness, 1, [0.20, 0.72, 0.30]); % vibrant green
hold(ax2, 'off');

xlim(ax2, [0.5, 1.5]);
xticks(ax2, []);
ylabel(ax2, 'FIM effectiveness', 'FontWeight', 'bold', 'Color', 'black');
set(ax2, 'FontWeight', 'bold', 'FontSize', 11, 'XColor', 'black', ...
    'YColor', 'black', 'Box', 'off', 'LineWidth', 1.2, 'TickDir', 'out');

% Ensure export directory exists
outputDir = fullfile('.', 'figures');
if ~exist(outputDir, 'dir')
    mkdir(outputDir);
end

% Save Figure 1
print(f1, fullfile(outputDir, 'FIM_motor_Score_Comparison.png'), '-dpng', '-r500');
print(f1, fullfile(outputDir, 'FIM_motor_Score_Comparison.svg'), '-dsvg');

% Save Figure 2
print(f2, fullfile(outputDir, 'FIM_effectiveness.png'), '-dpng', '-r500');
print(f2, fullfile(outputDir, 'FIM_effectiveness.svg'), '-dsvg');

%% Local functions
function values = numericColumn(column)
% Convert a numeric, cell, or string table column to a column vector.
    if isnumeric(column)
        values = double(column(:));
    elseif iscell(column)
        values = str2double(string(column(:)));
    else
        values = str2double(string(column(:)));
    end
end

function plotViolin(ax, values, center, faceColor)
% Draw a Gaussian-kernel violin and jittered observations on the supplied axes.
    values = values(isfinite(values));
    n = numel(values);
    if n == 0
        return;
    end

    valueRange = max(values) - min(values);
    if valueRange == 0
        valueRange = max(abs(values(1)) * 0.05, 1);
    end

    % Silverman's bandwidth with a safe fallback for small or constant samples.
    bandwidth = 1.06 * std(values) * n^(-1/5);
    bandwidth = max(bandwidth, valueRange / 40);

    % Grid padded slightly (1.2x bandwidth instead of 4x)
    gridValues = linspace(min(values) - 1.2 * bandwidth, ...
        max(values) + 1.2 * bandwidth, 150);

    z = (gridValues(:) - values(:).') ./ bandwidth;
    density = sum(exp(-0.5 * z.^2), 2) ./ (n * bandwidth * sqrt(2 * pi));
    density = density ./ max(density);

    % Trim tail ends where density is under 1% of peak height
    keep = density >= 0.01;
    gridValues = gridValues(keep);
    density = density(keep);

    violinWidth = 0.34;
    patch(ax, [center - violinWidth * density; ...
        flipud(center + violinWidth * density)], ...
        [gridValues(:); flipud(gridValues(:))], faceColor, ...
        'FaceAlpha', 0.3, 'EdgeColor', faceColor, 'LineWidth', 2);

    jitter = 0.075 * randn(n, 1);
    jitter = max(min(jitter, 0.22), -0.22);
    scatter(ax, center + jitter, values, 25, 'MarkerFaceColor', faceColor, ...
        'MarkerEdgeColor', 'none', 'MarkerFaceAlpha', 0.7);
end