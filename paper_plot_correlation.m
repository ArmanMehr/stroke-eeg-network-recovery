function [r, p] = paper_plot_correlation(ax, x, y, x_label, y_label, title_txt, opts)

    arguments
        ax
        x (1,:) double
        y (1,:) double
        x_label (1,:) char
        y_label (1,:) char
        title_txt (1,:) char
        opts.SubjectLabels = []
        opts.TextPosition = 'auto'
    end

    x = x(:);
    y = y(:);
    valid = isfinite(x) & isfinite(y);
    x = x(valid);
    y = y(valid);
    if ~isempty(opts.SubjectLabels)
        subj_labels = opts.SubjectLabels(valid);
    else
        subj_labels = [];
    end
    n = numel(x);

    [r_mat, p_mat] = corrcoef(x, y);
    r = r_mat(1, 2);
    p = p_mat(1, 2);

    fit_coeff = polyfit(x, y, 1);
    x_line = linspace(min(x), max(x), 200).';
    y_line = polyval(fit_coeff, x_line);

    residuals = y - polyval(fit_coeff, x);
    sigma_res = sqrt(sum(residuals.^2) / max(n - 2, 1));
    s_xx = sum((x - mean(x)).^2);
    ci_half = 1.96 * sigma_res * sqrt(1 / n + (x_line - mean(x)).^2 / s_xx);

    marker_color = [0.16 0.35 0.59];
    line_color = [0.70 0.17 0.17];

    hold(ax, 'on');

    if s_xx > 0
        y_band_up = y_line + ci_half;
        y_band_dn = y_line - ci_half;
        fill(ax, [x_line; flipud(x_line)], [y_band_up; flipud(y_band_dn)], ...
            marker_color, 'FaceAlpha', 0.16, 'EdgeColor', 'none', ...
            'HandleVisibility', 'off');
    end

    scatter(ax, x, y, 46, marker_color, 'filled', ...
        'MarkerFaceAlpha', 0.85, 'LineWidth', 0.6, 'MarkerEdgeColor', 'w');

    if ~isempty(subj_labels)
        text(ax, x, y, string(subj_labels), ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
            'FontSize', 7, 'Color', [0.3 0.3 0.3], 'Clipping', 'on');
    end

    plot(ax, x_line, y_line, '-', 'Color', line_color, 'LineWidth', 1.8);

    x_lo = min(x) - 0.07 * (max(x) - min(x));
    x_hi = max(x) + 0.07 * (max(x) - min(x));
    y_all = [y; y_line - ci_half; y_line + ci_half];
    y_lo = min(y_all) - 0.08 * (max(y_all) - min(y_all));
    y_hi = max(y_all) + 0.08 * (max(y_all) - min(y_all));
    ax.XLim = [x_lo, x_hi];
    ax.YLim = [y_lo, y_hi];

    box(ax, 'off');
    ax.FontName = 'Aptos';
    ax.FontSize = 10;
    ax.LineWidth = 0.8;
    ax.TickDir = 'out';
    ax.TickLength = [0.01 0.01];

    xlabel(ax, x_label, 'FontSize', 11);
    ylabel(ax, y_label, 'FontSize', 11);
    title(ax, title_txt, 'FontSize', 11.5,'FontWeight', 'bold');

    if p < 0.001
        line_p = '$p < 0.001$';
    else
        line_p = sprintf('p = %.3f', p);
    end
    stats_txt = {sprintf('r = %.3f', r), line_p, sprintf('N = %d', n)};

    switch opts.TextPosition
        case 'lowerright'
            text_x = 0.75;
            text_y = 0.05;
            text_va = 'bottom';
        case 'topright'
            text_x = 0.75;
            text_y = 0.95;
            text_va = 'top';
        otherwise % 'auto'
            if r > 0
                text_x = 0.05;
            else
                text_x = 0.75;
            end
            text_y = 0.95;
            text_va = 'top';
    end
    text(ax, text_x, text_y, stats_txt, 'Units', 'normalized', ...
        'VerticalAlignment', text_va, 'HorizontalAlignment', 'left', ...
        'FontSize', 9, ...
        'BackgroundColor', 'w', 'Margin', 2, 'EdgeColor', 'none');

    hold(ax, 'off');
end
