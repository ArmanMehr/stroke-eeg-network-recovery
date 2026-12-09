clc; clear; close all;

params.num_sub          = 27;
params.outlier_subjects = [26];
params.band             = 'High_Beta';
params.band_dir         = 'high_beta';
params.graph_percentage = 0.25;
params.nRand            = 500;
params.nSwapFactor      = 20;
params.force_recompute  = false;
params.show_subject_ids = false;

lesion_side = ["L",'R','R','R','R','L','R','R','R','R','R','R',...
    'L','R','L','R','L','R','L','L','L','R','L','R','L','R','L'];

data_dir          = fullfile('.', 'data');
demographics_path = fullfile(data_dir, 'Participant_Demographics.xlsx');
graphs_path       = fullfile(data_dir, 'graph_final_code.mat');

demog  = read_demographic_data(demographics_path);
graphs = load(graphs_path).graph;

subjects      = setdiff(1:params.num_sub, params.outlier_subjects);
admission_fim = demog.admission_score(subjects(:));
fim_eff           = (demog.discharge_score(subjects(:)) - demog.admission_score(subjects(:))) ./ (91 - demog.admission_score(subjects(:)));
band_label    = strrep(params.band, '_', '-');

fprintf('Directed correlation analyses | N = %d | %s band\n', ...
    numel(subjects), band_label);

sw_options = struct( ...
    'channel_map',      paper_motor_channels(), ...
    'graph_percentage', params.graph_percentage, ...
    'nRand',            params.nRand, ...
    'nSwapFactor',      params.nSwapFactor);

sw_cache = fullfile(data_dir, sprintf('sw_directed_%s_AllMotors_contra_ipsi_d%.2f.mat', ...
    params.band_dir, params.graph_percentage));

from_cache = ~params.force_recompute && exist(sw_cache, 'file') == 2;
if from_cache
    cached = load(sw_cache);
    from_cache = isfield(cached, 'subjects') && isfield(cached, 'sw_contra') ...
        && isfield(cached, 'sw_ipsi') ...
        && isequal(cached.subjects(:), subjects(:)) ...
        && numel(cached.sw_contra) == numel(subjects) ...
        && numel(cached.sw_ipsi) == numel(subjects);
    if ~from_cache
        warning('Cached SW file does not match the current subject list; recomputing.');
    end
end

if from_cache
    sw_contra = cached.sw_contra;
    sw_ipsi   = cached.sw_ipsi;
    fprintf('Loaded SW values from %s\n', sw_cache);
else
    fprintf('Computing SW values (%d subjects, %d surrogates each)...\n', ...
        numel(subjects), params.nRand);
    sw_contra = paper_compute_small_worldness(subjects, lesion_side, ...
        params.band, params.band_dir, 'All', 'contra', sw_options);
    sw_ipsi   = paper_compute_small_worldness(subjects, lesion_side, ...
        params.band, params.band_dir, 'All', 'ipsi', sw_options);
    save(sw_cache, 'sw_contra', 'sw_ipsi', 'subjects');
end

subjects      = subjects(:);            % column
sw_contra     = sw_contra(:);           % column
ge_ipsi_m1    = paper_extract_graph_feature(graphs, subjects, ...
    params.band, 'MotorCortex', 'ipsi', 'gefficiency');
ge_contra_m1  = paper_extract_graph_feature(graphs, subjects, ...
    params.band, 'MotorCortex', 'contra', 'gefficiency');
ge_ipsi_m1    = ge_ipsi_m1(:);          % column
ge_contra_m1  = ge_contra_m1(:);        % column
admission_fim = admission_fim(:);       % column
fim_eff           = fim_eff(:);                 % column

% Compute correlation between FIM Effectiveness and admission FIM for info
[temp_r, temp_p] = corrcoef(fim_eff(:), admission_fim(:));
fprintf('FIM Effectiveness vs admission FIM: r = %.3f, p = %.3f\n', temp_r(1,2), temp_p(1,2));
% Compute correlation between GE and admission FIM
[ge_adm_r, ge_adm_p] = corrcoef(ge_ipsi_m1(:), admission_fim(:));
fprintf('GE vs admission FIM: r = %.3f, p = %.3f\n', ge_adm_r(1,2), ge_adm_p(1,2));

if params.show_subject_ids; sl = {'SubjectLabels', subjects}; else; sl = {}; end

% ========== Figure 2: Contra- and Ipsilesional motor SW vs Admission FIM ==========
fig2 = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 18 9], 'Visible', 'off');
ax2a = subplot(1, 2, 1);

[r_sw_contra_fim, p_sw_contra_fim] = paper_plot_correlation(ax2a, sw_contra.', admission_fim.', ...
    'Small-Worldness (\sigma)', 'Admission FIM Motor Score', ...
    '(b) Contralesional Motor Network', sl{:});
[ci_sw_contra_lo, ci_sw_contra_hi] = pearson_ci(r_sw_contra_fim, numel(sw_contra));
fprintf('Contralesional SW vs admission FIM:  r = %.3f, 95%% CI [%.2f, %.2f], p = %.3f\n', ...
    r_sw_contra_fim, ci_sw_contra_lo, ci_sw_contra_hi, p_sw_contra_fim);

ax2b = subplot(1, 2, 2);
[r_sw_ipsi_fim, p_sw_ipsi_fim] = paper_plot_correlation(ax2b, sw_ipsi.', admission_fim.', ...
    'Small-Worldness (\sigma)', 'Admission FIM Motor Score', ...
    '(c) Ipsilesional Motor Network', sl{:});
[ci_sw_ipsi_lo, ci_sw_ipsi_hi] = pearson_ci(r_sw_ipsi_fim, numel(sw_ipsi));
fprintf('Ipsilesional SW vs admission FIM:    r = %.3f, 95%% CI [%.2f, %.2f], p = %.3f\n', ...
    r_sw_ipsi_fim, ci_sw_ipsi_lo, ci_sw_ipsi_hi, p_sw_ipsi_fim);

sgtitle('Motor-Network Small-Worldness vs Admission FIM', ...
    'FontSize', 12, 'FontWeight', 'bold');
paper_save_figure(fig2, 'fig2_SW_contra_ipsi_vs_admission_FIM');

% ========== Figure 3: Ipsi- and Contralesional M1 GE vs FIM Effectiveness ==========
fig3 = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 18 9], 'Visible', 'off');

ax3a = subplot(1, 2, 1);
[r_ge_contra_m1, p_ge_contra_m1] = paper_plot_correlation(ax3a, ge_contra_m1.', fim_eff.', ...
    'Global Efficiency', 'FIM Effectiveness', ...
    '(b) Contralesional M1', sl{:}, 'TextPosition', 'lowerright');
[ci_ge_contra_lo, ci_ge_contra_hi] = pearson_ci(r_ge_contra_m1, numel(ge_contra_m1));
fprintf('Contralesional M1 GE vs FIM Effectiveness: r = %.3f, 95%% CI [%.2f, %.2f], p = %.3f\n', ...
    r_ge_contra_m1, ci_ge_contra_lo, ci_ge_contra_hi, p_ge_contra_m1);


ax3b = subplot(1, 2, 2);
[r_ge_ipsi_m1, p_ge_ipsi_m1] = paper_plot_correlation(ax3b, ge_ipsi_m1.', fim_eff.', ...
    'Global Efficiency', 'FIM Effectiveness', ...
    '(c) Ipsilesional M1', sl{:}, 'TextPosition', 'lowerright');
[ci_ge_ipsi_lo, ci_ge_ipsi_hi] = pearson_ci(r_ge_ipsi_m1, numel(ge_ipsi_m1));
fprintf('Ipsilesional M1 GE vs FIM Effectiveness: r = %.3f, 95%% CI [%.2f, %.2f], p = %.3f\n', ...
    r_ge_ipsi_m1, ci_ge_ipsi_lo, ci_ge_ipsi_hi, p_ge_ipsi_m1);



sgtitle('M1 Global Efficiency vs FIM Effectiveness', ...
    'FontSize', 12, 'FontWeight', 'bold');
paper_save_figure(fig3, 'fig3_ipsi_contra_M1_GE_vs_FIM_Effectiveness');

fprintf('\n================ Directed correlation summary ================\n');
fprintf('2A) Contralesional motor SW ~ Admission FIM : r = %+.3f, 95%% CI [%.2f, %.2f], p = %.3f\n', ...
    r_sw_contra_fim, ci_sw_contra_lo, ci_sw_contra_hi, p_sw_contra_fim);
fprintf('2B) Ipsilesional motor SW   ~ Admission FIM : r = %+.3f, 95%% CI [%.2f, %.2f], p = %.3f\n', ...
    r_sw_ipsi_fim, ci_sw_ipsi_lo, ci_sw_ipsi_hi, p_sw_ipsi_fim);
fprintf('3A) Ipsilesional M1 GE      ~ FIM Effectiveness : r = %+.3f, 95%% CI [%.2f, %.2f], p = %.3f\n', ...
    r_ge_ipsi_m1, ci_ge_ipsi_lo, ci_ge_ipsi_hi, p_ge_ipsi_m1);
fprintf('3B) Contralesional M1 GE    ~ FIM Effectiveness : r = %+.3f, 95%% CI [%.2f, %.2f], p = %.3f\n', ...
    r_ge_contra_m1, ci_ge_contra_lo, ci_ge_contra_hi, p_ge_contra_m1);

function [ci_lo, ci_hi] = pearson_ci(r, n, n_covars)
    if nargin < 3
        n_covars = 0;
    end
    zr    = atanh(r);
    se    = 1 / sqrt(n - 3 - n_covars);
    ci_lo = tanh(zr - 1.96 * se);
    ci_hi = tanh(zr + 1.96 * se);
end
