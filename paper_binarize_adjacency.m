function adj_bin = paper_binarize_adjacency(weighted_adj, graph_percentage)

    upper_vals = triu(weighted_adj);
    sorted_vals = sort(upper_vals(upper_vals ~= 0), 'descend');

    n_nodes = size(weighted_adj, 1);
    n_edges = max(n_nodes, floor(numel(sorted_vals) * graph_percentage));
    n_edges = min(n_edges, numel(sorted_vals));
    threshold = sorted_vals(n_edges);

    adj_bin = double(weighted_adj >= threshold);
end
