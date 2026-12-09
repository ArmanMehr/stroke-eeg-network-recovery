function paper_save_figure(fig, base_name)

    if ~exist('figures', 'dir')
        mkdir('figures');
    end

    fig.Units = 'centimeters';
    canvas_size = fig.Position(3:4);

    fig.PaperUnits = 'centimeters';
    fig.PaperSize = canvas_size;
    fig.PaperPosition = [0 0 canvas_size];
    fig.PaperPositionMode = 'manual';

    print(fig, fullfile('figures', [base_name, '.png']), '-dpng', '-r600');
    print(fig, fullfile('figures', [base_name, '.svg']), '-dsvg');
    fprintf('  Figure saved to figures/%s.png and figures/%s.svg\n', base_name, base_name);
end
