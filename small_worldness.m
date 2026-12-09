function [sigma, gamma, lambda, C, Cr, L, Lr] = small_worldness(A, nRand, nSwapFactor)
%SMALL_WORLDNESS Compute the small-worldness coefficient sigma.
%
%   [sigma, gamma, lambda, C, Cr, L, Lr] = small_worldness(A, nRand, nSwapFactor)
%
%   Inputs:
%       A           - NxN adjacency matrix (undirected, binary or weighted).
%       nRand       - Number of random surrogate graphs (default: 20).
%       nSwapFactor - Number of attempted edge swaps per edge for each
%                     surrogate graph (default: 10).
%
%   Outputs:
%       sigma  - Small-worldness coefficient: sigma = (C/Cr) / (L/Lr)
%       gamma  - Normalized clustering: C / Cr
%       lambda - Normalized path length: L / Lr
%       C      - Average clustering coefficient of the input graph
%       Cr     - Mean clustering coefficient of the random surrogates
%       L      - Average shortest path length of the input graph
%       Lr     - Mean shortest path length of the random surrogates

    if nargin < 2 || isempty(nRand)
        nRand = 20;
    end
    if nargin < 3 || isempty(nSwapFactor)
        nSwapFactor = 10;
    end

    validateattributes(A, {'numeric', 'logical'}, {'square', '2d'}, mfilename, 'A');
    validateattributes(nRand, {'numeric'}, {'scalar', 'integer', 'positive'}, mfilename, 'nRand');
    validateattributes(nSwapFactor, {'numeric'}, {'scalar', 'integer', 'positive'}, mfilename, 'nSwapFactor');

    % Ensure binary, undirected, no self-loops (preserves edges from upper and lower triangles)
    A = double(A ~= 0);
    A = (A | A.');
    A(1:size(A, 1) + 1:end) = 0;
    A = double(A);

    % Metrics on the original graph
    [~, C] = clustering_coefficient(A);
    L = average_shortest_path_length(A);

    % Random surrogates
    CrVals = nan(nRand, 1);
    LrVals = nan(nRand, 1);

    m = nnz(triu(A, 1));
    nSwap = max(1, nSwapFactor * m);

    for r = 1:nRand
        Ar = degree_preserving_randomization(A, nSwap);

        [~, CrVals(r)] = clustering_coefficient(Ar);
        LrVals(r) = average_shortest_path_length(Ar);
    end

    Cr = mean(CrVals(isfinite(CrVals)));
    Lr = mean(LrVals(isfinite(LrVals)));

    if isnan(Cr) || Cr == 0 || isnan(Lr) || Lr == 0
        sigma = NaN; gamma = NaN; lambda = NaN;
        return;
    end

    gamma = C / Cr;
    lambda = L / Lr;
    sigma = gamma / lambda;
end

function L = average_shortest_path_length(A)
%AVERAGESHORTESTPATHLENGTH Compute the average shortest path length.

    G = graph(A);
    D = distances(G);
    D(1:size(D,1)+1:end) = NaN;
    d = D(isfinite(D));
    if isempty(d)
        L = NaN;
    else
        L = mean(d);
    end
end

function [C, Cavg] = clustering_coefficient(A)
%CLUSTERINGCOEFFICIENT Compute local and average clustering coefficients.

    A = double(A ~= 0);
    A(1:size(A,1)+1:end) = 0;
    n = size(A,1);
    C = zeros(n,1);
    for i = 1:n
        neighbors = find(A(i,:));
        k = numel(neighbors);
        if k < 2
            C(i) = 0;
        else
            S = A(neighbors, neighbors);
            E = nnz(triu(S,1));
            C(i) = 2 * E / (k * (k - 1));
        end
    end
    Cavg = mean(C);
end

function Ar = degree_preserving_randomization(A, nSwap)
%DEGREE_PRESERVING_RANDOMIZATION Randomize an undirected graph via double-edge swaps.

    n = size(A, 1);
    [u, v] = find(triu(A, 1));
    m = numel(u);
    
    if m < 2
        Ar = A;
        return;
    end

    adj = false(n);
    idx = sub2ind([n, n], u, v);
    adj(idx) = true;
    adj = adj | adj.';

    for t = 1:nSwap
        % Select two distinct edges e1 and e2 uniformly at random
        e1 = randi(m);
        e2 = randi(m - 1);
        if e2 >= e1
            e2 = e2 + 1;
        end

        a = u(e1); b = v(e1);
        c = u(e2); d = v(e2);

        % Edges must not share any vertices (requires 4 distinct vertices)
        if a == c || a == d || b == c || b == d
            continue;
        end

        % Randomly choose swap orientation
        if rand < 0.5
            x1 = a; y1 = d;
            x2 = c; y2 = b;
        else
            x1 = a; y1 = c;
            x2 = b; y2 = d;
        end

        % Ensure u < v formatting
        if x1 > y1, tmp = x1; x1 = y1; y1 = tmp; end
        if x2 > y2, tmp = x2; x2 = y2; y2 = tmp; end

        % Reject swap if either proposed edge already exists (avoids multigraphs)
        if adj(x1, y1) || adj(x2, y2)
            continue;
        end

        % Perform swap
        adj(a, b) = false; adj(b, a) = false;
        adj(c, d) = false; adj(d, c) = false;
        adj(x1, y1) = true; adj(y1, x1) = true;
        adj(x2, y2) = true; adj(y2, x2) = true;

        u(e1) = x1; v(e1) = y1;
        u(e2) = x2; v(e2) = y2;
    end

    Ar = double(adj);
    Ar(1:n+1:end) = 0;
end