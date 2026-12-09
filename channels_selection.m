clc; clear; close all;
% =========================================================================
% Figure 1 - Channel selection schematic (paper)
% 1 x 4 subplot: All motor / Premotor / Primary motor / Somatosensory
% Both hemispheres combined (no L / R), head outline with ears & nose.
% =========================================================================

%% Parameters
data_path = 'data\locations.mat';
save_name = 'figure1_channels_selection';

%% Electrode coordinates (192-channel montage, nose pointing up)
load(data_path, 'locations');
theta = locations.theta + 90;
radius = locations.radius;
[x, y] = pol2cart(deg2rad(theta), radius);

%% Region channel definitions (both hemispheres combined)
pmc_ch = unique([169:173, 7, 163:167, 154:158, ...
                 65, 59, 52, 44, 8, 9, 17, 43, 51, 16, 24, 42, 50, 57, 64, 58]);
m1_ch  = unique([142, 135, 127, 118, 117, 126, 134, 141, ...
                 76:79, 66, 60, 53, 45]);
s1_ch  = unique([140, 133, 125, 115, 116, 124, 132, ...
                 84:87, 93, 94, 95]);
all_ch = unique([pmc_ch, m1_ch, s1_ch]);

%% Colors
c_pmc  = [0.16 0.55 0.32];    % green  - premotor cortex
c_m1   = [0.88 0.66 0.11];    % yellow - primary motor cortex
c_s1   = [0.52 0.31 0.75];    % purple - somatosensory cortex
c_ref  = [0.82 0.82 0.82];    % grey   - remaining montage
c_head = [0.42 0.42 0.42];    % grey   - head outline
c_text = [0.15 0.15 0.15];

% Per-channel region color
region_color = zeros(192, 3);
pmc_mask = ismember(1:192, pmc_ch);
m1_mask  = ismember(1:192, m1_ch);
s1_mask  = ismember(1:192, s1_ch);
for dim = 1:3
    region_color(pmc_mask, dim) = c_pmc(dim);
    region_color(m1_mask,  dim) = c_m1(dim);
    region_color(s1_mask,  dim) = c_s1(dim);
end

%% Panels
panel_name = {'All Motor Channels', 'Premotor Cortex', ...
              'Primary Motor Cortex', 'Somatosensory Cortex'};
panel_ch   = {all_ch, pmc_ch, m1_ch, s1_ch};

fig = figure('Color', 'white', 'Units', 'centimeters', 'Position', [1 1 25.5 8.6]);

margin = 0.035; gap = 0.02; y_bot = 0.14; y_top = 0.97;
w_tile = (1 - 2*margin - 3*gap) / 4;

for k = 1:4
    ax = axes(fig, 'Position', [margin + (w_tile + gap)*(k-1)  y_bot  w_tile  y_top-y_bot]);
    hold(ax, 'on');

    sel = panel_ch{k};

    % ---- Head outline (circle, ears, nose) ----
    draw_scalp_head(ax, 0.72, c_head);

    % ---- Remaining montage for context ----
    ref_ch = setdiff(1:192, sel);
    if ~isempty(ref_ch)
        scatter(ax, x(ref_ch), y(ref_ch), 10, c_ref, 'filled', ...
            'HandleVisibility', 'off');
    end

    % ---- Selected channels ----
    marker_opts = {'filled', 'MarkerFaceAlpha', 0.92, ...
                   'MarkerEdgeColor', 'w', 'LineWidth', 0.7};
    if k == 1
        % All motor channels: one color per region
        pmc_sel = ismember(sel, pmc_ch);
        m1_sel  = ismember(sel, m1_ch);
        s1_sel  = ismember(sel, s1_ch);
        scatter(ax, x(sel(pmc_sel)), y(sel(pmc_sel)), 58, c_pmc, marker_opts{:});
        scatter(ax, x(sel(m1_sel)),  y(sel(m1_sel)),  58, c_m1,  marker_opts{:});
        scatter(ax, x(sel(s1_sel)),  y(sel(s1_sel)),  58, c_s1,  marker_opts{:});
    else
        scatter(ax, x(sel), y(sel), 58, region_color(sel, :), marker_opts{:});
    end

    axis(ax, 'equal'); axis(ax, 'off');
    set(ax, 'XLim', [-0.80 0.80], 'YLim', [-0.76 0.84]);
    title(ax, panel_name{k}, 'FontSize', 12, 'FontWeight', 'bold', 'Color', c_text);
end

%% Figure-level legend
lg_ax = axes(fig, 'Position', [0.01 0.012 0.98 0.10], 'Visible', 'off', ...
    'XLim', [0 1], 'YLim', [0 1]);
hold(lg_ax, 'on');
entries = {c_pmc, 'Premotor Cortex'; c_m1, 'Primary Motor Cortex'; c_s1, 'Somatosensory Cortex'};
step = 0.17;
for i = 1:size(entries, 1)
    px = 0.5 - step + (i - 1)*step;
    plot(lg_ax, px, 0.5, 's', 'MarkerSize', 12, ...
        'MarkerFaceColor', entries{i, 1}, 'MarkerEdgeColor', 'w', 'LineWidth', 0.7);
    text(lg_ax, px + 0.018, 0.5, entries{i, 2}, 'FontSize', 9, ...
        'Color', c_text, 'VerticalAlignment', 'middle');
end

%% Save
paper_save_figure(fig, save_name);

% ==================== helper ====================
function draw_scalp_head(ax, r, color)
    th = linspace(0, 2*pi, 400);
    plot(ax, r*cos(th), r*sin(th), '-', 'Color', color, 'LineWidth', 1.5);

    % Nose (top)
    nose_w = 0.028; nose_h = 0.055;
    fill(ax, [-nose_w nose_w 0], [r r+nose_h r+nose_h+0.025], color, ...
        'EdgeColor', color, 'LineWidth', 1.2);

    % Ears (sides)
    ear_w = 0.035; ear_h = 0.065;
    for s = [-1 1]
        fill(ax, [s*(r+ear_w) s*r s*r], [ear_h -ear_h 0]*0.5, color, ...
            'EdgeColor', color, 'LineWidth', 1.2);
    end
end
