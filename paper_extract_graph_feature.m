function values = paper_extract_graph_feature(graphs, subject_ids, band_name, region, hemisphere, feature)

    n_sub = numel(subject_ids);
    values = zeros(n_sub, 1);

    for k = 1:n_sub
        sub_fieldname = sprintf('sub%d_%s', subject_ids(k), band_name);
        values(k) = graphs.(sub_fieldname).(region).(hemisphere).(feature);
    end
end
