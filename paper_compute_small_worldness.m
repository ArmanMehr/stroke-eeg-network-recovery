function sigma_values = paper_compute_small_worldness(subject_ids, lesion_side, band_name, band_dir, region, hemisphere, options)

    required_fields = {'channel_map', 'graph_percentage', 'nRand', 'nSwapFactor'};
    assert(all(isfield(options, required_fields)), ...
        'options must provide channel_map, graph_percentage, nRand and nSwapFactor.');

    n_sub = numel(subject_ids);
    sigma_cell = cell(n_sub, 1);

    parfor k = 1:n_sub
        s = subject_ids(k);

        file_name = sprintf('sub%d_%s', s, band_name);
        file_path = fullfile('data', 'plv-sig', band_dir, [file_name, '.mat']);
        loaded = load(file_path);
        plv_matrix = loaded.(file_name).(file_name);

        sub_mat = paper_select_submatrix(plv_matrix, s, hemisphere, region, ...
            options.channel_map, lesion_side);
        adj_bin = paper_binarize_adjacency(sub_mat, options.graph_percentage);

        sigma_cell{k} = small_worldness(adj_bin, options.nRand, options.nSwapFactor);
        fprintf('  [%s / %s / %s] subject %2d/%d: sigma = %.4f\n', ...
            band_name, region, hemisphere, s, subject_ids(end), sigma_cell{k});
    end

    sigma_values = vertcat(sigma_cell{:});
end
