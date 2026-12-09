clc; clear; close all;

% ========== Parameters ==========
params.target_subject    = 1;
params.band              = 'High_Beta';
params.band_dir          = 'high_beta';
params.graph_percentage  = 0.08;
params.region            = 'All';
params.save_name         = 'fig_pipeline_motor_connectivity';

% ========== Demographics: lesion side ==========
demog = read_demographic_data('data\Participant_Demographics.xlsx');
lesion_str = strtrim(string(demog.lesion_site_sub(params.target_subject)));
lesion_hemi = lesion_str.extractBefore(" ");

channel_map = paper_motor_channels();
roi = channel_map.(params.region);
nodes_R = roi.R;
nodes_L = roi.L;

if lesion_hemi == "L"
    nodes_ipsi = nodes_L;  nodes_contra = nodes_R;
else
    nodes_ipsi = nodes_R;  nodes_contra = nodes_L;
end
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
    172,173,57,58,59,60,154,155,156,157,158,134,135,140,141,142,126,127,117,118];

x_nodes = x_all(selected_ch(nodes));
y_nodes = y_all(selected_ch(nodes));
is_ipsi = ismember(nodes, nodes_ipsi);

% ========== Node size from degree (scaled 12–100 pt2) ==========
deg = sum(adj_bin, 2);
deg_scale = 12 + 88 * (deg - min(deg)) / max(max(deg - min(deg)), 1);

% ========== Figure (Formatted for Flowchart Block) ==========
fig = figure('Color', 'w', 'Units', 'centimeters', 'Position', [2 2 10 10], ...
    'Visible', 'off');

% Full-bleed axes box (no outer margin)
ax = axes(fig, 'Position', [0 0 1 1]);
hold(ax, 'on');

% --- Head outline ---
head_r = 0.52;
draw_head(ax, head_r);

% --- Edges ---
[e_from, e_to] = find(triu(adj_bin, 1));
if ~isempty(e_from)
    xx = [x_nodes(e_from), x_nodes(e_to), nan(numel(e_from), 1)].';
    yy = [y_nodes(e_from), y_nodes(e_to), nan(numel(e_from), 1)].';
    plot(ax, xx(:), yy(:), '-', 'Color', [0.70 0.70 0.70], 'LineWidth', 0.8, ...
        'HandleVisibility', 'off');
end

% --- Motor Nodes (Ipsilesional = Red, Contralesional = Blue) ---
ipsi_color   = [0.83 0.18 0.20];
contra_color = [0.16 0.35 0.59];

scatter(ax, x_nodes(is_ipsi), y_nodes(is_ipsi), deg_scale(is_ipsi), ...
    ipsi_color, 'filled', 'MarkerFaceAlpha', 0.90, ...
    'MarkerEdgeColor', 'w', 'LineWidth', 0.4);

scatter(ax, x_nodes(~is_ipsi), y_nodes(~is_ipsi), deg_scale(~is_ipsi), ...
    contra_color, 'filled', 'MarkerFaceAlpha', 0.90, ...
    'MarkerEdgeColor', 'w', 'LineWidth', 0.4);

axis(ax, 'equal'); axis(ax, 'off');

% Tight axis limits cropped right around head outline, ears, and nose
set(ax, 'XLim', [-0.58 0.58], 'YLim', [-0.58 0.58]);
hold(ax, 'off');

% Save figure with transparent background option
exportgraphics(fig, [params.save_name, '.png'], ...
    'BackgroundColor', 'none', 'Resolution', 600);

% ==================== helpers ====================
function draw_head(ax, r)
    th = linspace(0, 2*pi, 360);
    plot(ax, r*cos(th), r*sin(th), '-', 'Color', [0.50 0.50 0.50], 'LineWidth', 1.4);
    
    % Nose
    nose_w = 0.025; nose_h = 0.05;
    fill(ax, [-nose_w nose_w 0], [r r+nose_h r+nose_h+0.02], ...
        [0.50 0.50 0.50], 'EdgeColor', [0.50 0.50 0.50], 'LineWidth', 1.2);
    
    % Left ear
    ear_w = 0.035; ear_h = 0.06;
    fill(ax, [-r-ear_w -r -r], [ ear_h -ear_h 0]*0.5, ...
        [0.50 0.50 0.50], 'EdgeColor', [0.50 0.50 0.50], 'LineWidth', 1.2);
    
    % Right ear
    fill(ax, [r+ear_w r r], [ ear_h -ear_h 0]*0.5, ...
        [0.50 0.50 0.50], 'EdgeColor', [0.50 0.50 0.50], 'LineWidth', 1.2);
end