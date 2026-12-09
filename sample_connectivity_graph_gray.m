clc; clear; close all;

% ========== Parameters ==========
params.target_subject    = 6;
params.band              = 'High_Beta';
params.band_dir          = 'high_beta';
params.graph_percentage  = 0.1;
params.region            = 'All';
params.save_name         = 'figures/fig_pipeline_motor_connectivity_gray';

% ========== Demographics: lesion side ==========
demog = read_demographic_data('data\Participant_Demographics.xlsx');
lesion_str = strtrim(string(demog.lesion_site_sub(params.target_subject)));
lesion_hemi = lesion_str.extractBefore(" ");

channel_map = paper_motor_channels();
roi = channel_map.(params.region);

nodes_R = roi.R;
nodes_L = roi.L;

if lesion_hemi == "L"
    nodes_ipsi = nodes_L;
    nodes_contra = nodes_R;
else
    nodes_ipsi = nodes_R;
    nodes_contra = nodes_L;
end

% Only the motor-region channels are plotted.
nodes = unique([nodes_ipsi, nodes_contra]);

% ========== Load PLV & build binary adjacency ==========
file_name = sprintf('sub%d_%s', params.target_subject, params.band);
file_path = fullfile('data', 'plv-sig', params.band_dir, [file_name, '.mat']);

loaded = load(file_path);
plv_matrix = loaded.(file_name).(file_name);

sub_mat = plv_matrix(nodes, nodes);

adj_bin = paper_binarize_adjacency(sub_mat, params.graph_percentage);
adj_bin = adj_bin | adj_bin.';
adj_bin = adj_bin - diag(diag(adj_bin));   % clear diagonal

% ========== Node coordinates from 192-channel montage ==========
load('data\locations.mat');

theta = locations.theta + 90;
radius = locations.radius;
[x_all, y_all] = pol2cart((pi/180).*theta, radius);

selected_ch = [7,8,9,16,17,24,42,43,44,45,50,51,52,53,63,64,65,66,...
    76,77,78,79,80,84,85,86,87,88,93,94,95,...
    115,116,124,125,132,133,163,164,165,166,167,169,170,171,...
    172,173,57,58,59,60,154,155,156,157,158,134,135,140,141,142,...
    126,127,117,118];

x_nodes = x_all(selected_ch(nodes));
y_nodes = y_all(selected_ch(nodes));

% ========== Fixed node size ==========
% Use one uniform node size for all motor channels.
node_size = 45;

% ========== Gray figure colors ==========
% These are the dominant colors sampled from the supplied reference image.
head_gray = [191 191 191] / 255;   % #BFBFBF
black     = [0 0 0];               % #000000
red       = [255 0 0] / 255;       % #FF0000

% ========== Figure ==========
fig = figure('Color', 'w', ...
    'Units', 'centimeters', ...
    'Position', [2 2 10 10], ...
    'Visible', 'off');

ax = axes(fig, 'Position', [0 0 1 1]);
hold(ax, 'on');

% Use the gray head composition: a large filled gray head with black
% outline, simple side ears, and a right-facing nose.
draw_reference_head(ax, 0.52, head_gray, black);

% ========== Red network connections ==========
[e_from, e_to] = find(triu(adj_bin, 1));

if ~isempty(e_from)
    xx = [x_nodes(e_from), x_nodes(e_to), nan(numel(e_from), 1)].';
    yy = [y_nodes(e_from), y_nodes(e_to), nan(numel(e_from), 1)].';

    plot(ax, xx(:), yy(:), '-', ...
        'Color', red, ...
        'LineWidth', 1.2, ...
        'HandleVisibility', 'off');
end

% ========== Motor nodes ==========
% Motor nodes are uniform black filled circles with no outer edge.
scatter(ax, x_nodes, y_nodes, node_size, ...
    'MarkerFaceColor', black, ...
    'MarkerEdgeColor', 'none', ...
    'MarkerFaceAlpha', 1.0);

axis(ax, 'equal');
axis(ax, 'off');

% Same compact framing used by the original code.
set(ax, 'XLim', [-0.58 0.58], 'YLim', [-0.58 0.58]);

hold(ax, 'off');

% ========== Save ==========
exportgraphics(fig, [params.save_name, '.png'], ...
    'BackgroundColor', 'white', ...
    'Resolution', 600);

print(fig, [params.save_name, '.svg'], '-dsvg');

close(fig);

% ==================== helper ====================
function draw_reference_head(ax, r, gray, black)

    % Main head fill + outline.
    th = linspace(0, 2*pi, 720);
    x = r*cos(th);
    y = r*sin(th);

    fill(ax, x, y, gray, ...
        'EdgeColor', black, ...
        'LineWidth', 1.6, ...
        'HandleVisibility', 'off');

    % Nose on the right side.
    nose_w = 0.026;
    nose_h = 0.060;

    fill(ax, ...
        [r, r + nose_h, r, r], ...
        [-nose_w, 0, nose_w, -nose_w], ...
        gray, ...
        'EdgeColor', black, ...
        'LineWidth', 1.4, ...
        'HandleVisibility', 'off');

    % Left ear.
    ear_w = 0.050;
    ear_h = 0.070;

    fill(ax, ...
        [-r-ear_w, -r, -r], ...
        [0, ear_h, -ear_h], ...
        gray, ...
        'EdgeColor', black, ...
        'LineWidth', 1.4, ...
        'HandleVisibility', 'off');

    % Right ear.
    fill(ax, ...
        [r+ear_w, r, r], ...
        [0, ear_h, -ear_h], ...
        gray, ...
        'EdgeColor', black, ...
        'LineWidth', 1.4, ...
        'HandleVisibility', 'off');
end
