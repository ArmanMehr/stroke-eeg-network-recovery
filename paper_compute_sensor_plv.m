close all
clc
clear all

% Define the base directory and file prefix
baseDir = fullfile('.', 'data');
filePrefix = 'sub';

% Left and right index
left = [9 16 17 22:24 27:30 32:79 81:87 89:107 109:111 119 189:192];
right = [1:7 10:14 18:20 25 113:118 121:188];
motor_channels = [7,8,9,16,17,24,42,43,44,45,50,51,52,53,63,64,65,66,...
    76,77,78,79,80,84,85,86,87,88,93,94,95,...
    115,116,124,125,132,133,163,164,165,166,167,169,170,171,...
    172,173,57,58,59,60,154,155,156,157,158,134,135,140,141,142,126,127,117,118];

result_total = ([]);

Fs = 1000;
% Iterate through files sub01 to sub27
for counter_data = 1:27
    counter_data
    % Create the file name using sprintf to pad the number with leading zeros
    folderName = sprintf('%s%02d', filePrefix, counter_data);
    fileName = [folderName, '.mat'];
    % Full path to the file
    fullPath = fullfile(baseDir, folderName, fileName);
    
    disp(fullPath)
    % Load data total
    data_total = load(fullPath);
    data_total = data_total.data;
    
    % Apply downsampling along the second dimension with anti-aliasing filtering
    
    % Downsampling factor
    downsampleFactor = 1;
    
    % lpf = designfilt('lowpassfir', 'FilterOrder', 50, 'CutoffFrequency', 1/downsampleFactor);
    %
    % % Initialize downsampled array
    % downsampledArray = zeros(size(data_total, 1), size(data_total, 2)/downsampleFactor, size(data_total, 3));
    %
    % % Loop over the first dimension
    % for i = 1:size(data_total, 1)
    %     % Filter along the second dimension using filtfilt
    %     filteredSignal = filtfilt(lpf, squeeze(data_total(i, :, :)));
    %
    %     % Downsample the filtered signal along the columns (second dimension)
    %     downsampledSignal = downsample(filteredSignal, downsampleFactor);
    %
    %     % Store the downsampled signal in the output array
    %     downsampledArray(i, :, :) = downsampledSignal;
    % end
    
    
    % filter in selected band
    filtSpec_alpha.order = 50;
    filtSpec_alpha.range = [8 12]; %alpha range
    bpFilt_alpha = designfilt('bandpassfir','FilterOrder',filtSpec_alpha.order, ...
        'CutoffFrequency1',filtSpec_alpha.range(1),'CutoffFrequency2',filtSpec_alpha.range(2), ...
        'SampleRate',Fs/downsampleFactor);
    
    filtSpec_beta.order = 50;
    filtSpec_beta.range = [25 30]; %high-beta range used by figures.m
    bpFilt_beta = designfilt('bandpassfir','FilterOrder',filtSpec_beta.order, ...
        'CutoffFrequency1',filtSpec_beta.range(1),'CutoffFrequency2',filtSpec_beta.range(2), ...
        'SampleRate',Fs/downsampleFactor);
    
    filtSpec_gamma.order = 50;
    filtSpec_gamma.range = [35 45]; %gamma range
    bpFilt_gamma = designfilt('bandpassfir','FilterOrder',filtSpec_gamma.order, ...
        'CutoffFrequency1',filtSpec_gamma.range(1),'CutoffFrequency2',filtSpec_gamma.range(2), ...
        'SampleRate',Fs/downsampleFactor);
    
    
    downsampledArray = data_total;
    filteredData_alpha = zeros(size(downsampledArray));
    filteredData_beta = zeros(size(downsampledArray));
    filteredData_gamma = zeros(size(downsampledArray));
    for i = 1:size(downsampledArray,1)
        filteredData_alpha(i,:,:) = filtfilt(bpFilt_alpha,squeeze(downsampledArray(i,:,:)));
        filteredData_beta(i,:,:) = filtfilt(bpFilt_beta,squeeze(downsampledArray(i,:,:)));
        filteredData_gamma(i,:,:) = filtfilt(bpFilt_gamma,squeeze(downsampledArray(i,:,:)));
    end
    
    
    % % % downsampledArray = data_total;
    % % %
    % % % filteredData_alpha = zeros(size(downsampledArray));
    % % % filteredData_beta = zeros(size(downsampledArray));
    % % % filteredData_gamma = zeros(size(downsampledArray));
    % % % for i = 1:size(downsampledArray,1)
    % % %     filteredData_alpha(i,:,:) = bandpass(squeeze(downsampledArray(i,:,:)),[8 12],Fs);
    % % %     filteredData_beta(i,:,:) = bandpass(squeeze(downsampledArray(i,:,:)),[15 25],Fs);
    % % %     filteredData_gamma(i,:,:) = bandpass(squeeze(downsampledArray(i,:,:)),[35 45],Fs);
    % % % end
    plv_alpha = pn_eegPLV(filteredData_alpha);
    plv_beta = pn_eegPLV(filteredData_beta);
    plv_gamma = pn_eegPLV(filteredData_gamma);
    
    plv_sub.alpha = plv_alpha;
    plv_sub.beta = plv_beta;
    plv_sub.gamma = plv_gamma;
    
    
    fileName_new = [folderName,'_plv_newfilter1', '.mat'];
    % Full path to the file
    fullPath_new = fullfile(baseDir, folderName, fileName_new);
    save(fullPath_new,'plv_sub')

    % load(fullPath_new)
    
    
    
    
    %average over trial
    avgplv_alpha = squeeze(mean(plv_sub.alpha,1));
    avgplv_beta = squeeze(mean(plv_sub.beta,1));
    avgplv_gamma = squeeze(mean(plv_sub.gamma,1));

    % Save the selected 65-channel high-beta matrix in the format used by figures.m.
    plv_name = sprintf('sub%d_High_Beta', counter_data);
    plv_payload.(plv_name).(plv_name) = avgplv_beta(motor_channels, motor_channels);
    plv_dir = fullfile(baseDir, 'plv-sig', 'high_beta');
    if ~exist(plv_dir, 'dir'); mkdir(plv_dir); end
    save(fullfile(plv_dir, [plv_name, '.mat']), '-struct', 'plv_payload');
    clear plv_payload
    
    
    %binary graph
    avgplv_alpha_binary = avgplv_alpha;
    avgplv_alpha_binary(avgplv_alpha_binary>=mean(avgplv_alpha_binary,'all')) = 1;
    avgplv_alpha_binary(avgplv_alpha_binary<mean(avgplv_alpha_binary,'all')) = 0;
    
    avgplv_beta_binary = avgplv_beta;
    avgplv_beta_binary(avgplv_beta_binary>=mean(avgplv_beta_binary,'all')) = 1;
    avgplv_beta_binary(avgplv_beta_binary<mean(avgplv_beta_binary,'all')) = 0;
    
    avgplv_gamma_binary = avgplv_gamma;
    avgplv_gamma_binary(avgplv_gamma_binary>=mean(avgplv_gamma_binary,'all')) = 1;
    avgplv_gamma_binary(avgplv_gamma_binary<mean(avgplv_gamma_binary,'all')) = 0;
    
    
    %clustering coefficient
    %Weighted
    [result_total.acc_w_alpha(counter_data), result_total.c_acc_w_alpha(counter_data,:), result_total.asymmetry_acc_w_alpha(counter_data)] = weighted_avgClusteringCoefficient(avgplv_alpha, left, right);
    [result_total.acc_w_beta(counter_data), result_total.c_acc_w_beta(counter_data,:), result_total.asymmetry_acc_w_beta(counter_data)] = weighted_avgClusteringCoefficient(avgplv_beta, left, right);
    [result_total.acc_w_gamma(counter_data), result_total.c_acc_w_gamma(counter_data,:), result_total.asymmetry_acc_w_gamma(counter_data)] = weighted_avgClusteringCoefficient(avgplv_gamma, left, right);
    
    %Binary
    [result_total.acc_b_alpha(counter_data), result_total.c_acc_b_alpha(counter_data,:), result_total.asymmetry_acc_b_alpha(counter_data)] = avgClusteringCoefficient(avgplv_alpha_binary, left, right);
    [result_total.acc_b_beta(counter_data), result_total.c_acc_b_beta(counter_data,:), result_total.asymmetry_acc_b_beta(counter_data)] = avgClusteringCoefficient(avgplv_beta_binary, left, right);
    [result_total.acc_b_gamma(counter_data), result_total.c_acc_b_gamma(counter_data,:), result_total.asymmetry_acc_b_gamma(counter_data)] = avgClusteringCoefficient(avgplv_gamma_binary, left, right);
    
    
    %global efficiency
    %Weighted
    [result_total.age_w_alpha(counter_data), result_total.ge_age_w_alpha(counter_data,:), result_total.asymmetry_age_w_alpha(counter_data)] = avgGlobalEfficeincy(avgplv_alpha, left, right);
    [result_total.age_w_beta(counter_data), result_total.ge_age_w_beta(counter_data,:), result_total.asymmetry_age_w_beta(counter_data)] = avgGlobalEfficeincy(avgplv_beta, left, right);
    [result_total.age_w_gamma(counter_data), result_total.ge_age_w_gamma(counter_data,:), result_total.asymmetry_age_w_gamma(counter_data)] = avgGlobalEfficeincy(avgplv_gamma, left, right);
    
    %Binary
    [result_total.age_b_alpha(counter_data), result_total.ge_age_b_alpha(counter_data,:), result_total.asymmetry_age_b_alpha(counter_data)] = avgGlobalEfficeincy(avgplv_alpha_binary, left, right);
    [result_total.age_b_beta(counter_data), result_total.ge_age_b_beta(counter_data,:), result_total.asymmetry_age_b_beta(counter_data)] = avgGlobalEfficeincy(avgplv_beta_binary, left, right);
    [result_total.age_b_gamma(counter_data), result_total.ge_age_b_gamma(counter_data,:), result_total.asymmetry_age_b_gamma(counter_data)] = avgGlobalEfficeincy(avgplv_gamma_binary, left, right);
    
    %small worldness
    %Weighted
    [result_total.sw_w_alpha(counter_data), result_total.asymmetry_sw_w_alpha(counter_data)] = SmallWorld(avgplv_alpha,left,right,"weighted");
    [result_total.sw_w_beta(counter_data), result_total.asymmetry_sw_w_beta(counter_data)] = SmallWorld(avgplv_beta,left,right,"weighted");
    [result_total.sw_w_gamma(counter_data), result_total.asymmetry_sw_w_gamma(counter_data)] = SmallWorld(avgplv_gamma,left,right,"weighted");
    
    %Binary
    [result_total.sw_b_alpha(counter_data), result_total.asymmetry_sw_b_alpha(counter_data)] = SmallWorld(avgplv_alpha_binary,left,right,"binary");
    [result_total.sw_b_beta(counter_data), result_total.asymmetry_sw_b_beta(counter_data)] = SmallWorld(avgplv_beta_binary,left,right,"binary");
    [result_total.sw_b_gamma(counter_data), result_total.asymmetry_sw_b_gamma(counter_data)] = SmallWorld(avgplv_gamma_binary,left,right,"binary");
    
    
    
    
end




demographic = read_demographic_data(fullfile(baseDir, 'Participant_Demographics.xlsx'));
result_total.demographic = demographic;
adm = demographic.admission_score;
disch = demographic.discharge_score;
result_total.improve_rate = (disch-adm)./adm;




%%
function [acc, c, asymmetry] = weighted_avgClusteringCoefficient(graph, left, right)
deg = (size(graph,1)-1)*ones(size(graph,1),1); %Determine node degrees
cn = diag(graph.^(1/3)*triu(graph.^(1/3))*graph.^(1/3)); %Number of triangles for each node

%The local clustering coefficient of each node
c = zeros(size(deg));
c(deg > 1) = 2 * cn(deg > 1) ./ (deg(deg > 1).*(deg(deg > 1) - 1));

%Average clustering coefficient of the graph
acc = mean(c(deg > 1));

%
c_right = c(right);
c_left = c(left);
asymmetry = (sum(c_right)-sum(c_left))/(sum(c_right)+sum(c_left));
end

function [acc, c, asymmetry] = avgClusteringCoefficient(graph, left, right)
deg = sum(graph, 2); %Determine node degrees
cn = diag(graph*triu(graph)*graph); %Number of triangles for each node

%The local clustering coefficient of each node
c = zeros(size(deg));
c(deg > 1) = 2 * cn(deg > 1) ./ (deg(deg > 1).*(deg(deg > 1) - 1));

%Average clustering coefficient of the graph
acc = mean(c(deg > 1));

%
c_right = c(right);
c_left = c(left);
asymmetry = (sum(c_right)-sum(c_left))/(sum(c_right)+sum(c_left));
end

function [CIJ] = makerandCIJ_und(N,K)
ind = triu(~eye(N));
i = find(ind);
rp = randperm(length(i));
irp = i(rp);

CIJ = zeros(N);
CIJ(irp(1:K)) = 1;
CIJ = CIJ+CIJ';         % symmetrize
end

function [total_GE, GE, asymmetry_GE] = avgGlobalEfficeincy(plv_matrix, left, right)
n = size(plv_matrix,1);

G = graph(plv_matrix);
Dtotal = distances(G);
Dtotal(Dtotal == 0) = Inf;
GE = ((sum(1./(Dtotal)))./(n*(n-1)))';
% WeightedEG = (sum(sum(1./(Dtotal+eye(n)))) - n)/(n*(n-1));

GE_right = GE(right);
GE_left = GE(left);
asymmetry_GE = (sum(GE_right)-sum(GE_left))/(sum(GE_right)+sum(GE_left));
total_GE = sum(GE,1);
end

function [plv] = pn_eegPLV(eegData)

numChannels = size(eegData, 1);
sample_size = size(eegData, 2);

for channelCount = 1:numChannels
    filteredData(channelCount, :, :) = angle(hilbert(squeeze(eegData(channelCount, :, :))));
end
plv = zeros(size(filteredData, 3), numChannels, numChannels);
for channelCount = 1:numChannels
    channelData = squeeze(filteredData(channelCount, :, :));
    for compareChannelCount = channelCount+1:numChannels
        compareChannelData = squeeze(filteredData(compareChannelCount, :, :));
        value = abs(sum(exp(1i*(  channelData - compareChannelData )), 1))/sample_size;
        plv(:, channelCount, compareChannelCount) = value;
        plv(:, compareChannelCount,channelCount) = value;
        
    end
end
plv = squeeze(plv);
end



function [SW, SW_asymmetry] = SmallWorld(matrix,left,right,bw_cond)
if bw_cond == "binary"
    [acc_total, ~, asymmetry_acc] = avgClusteringCoefficient(matrix,left,right);
elseif bw_cond == "weighted"
    [acc_total, ~, asymmetry_acc] = weighted_avgClusteringCoefficient(matrix,left,right);
end

G = graph(matrix);
pl = distances(G);
G_pl = sum(pl,1)/2/192;
pl_right = G_pl(right);
pl_left = G_pl(left);
asymmetry_pl = (sum(pl_right)-sum(pl_left))/(sum(pl_right)+sum(pl_left));
pl_total = sum(G_pl);

Niter = 400;
acc_CIJ = zeros(Niter,1);
asymmetry_CIJ = zeros(Niter,1);
asymmetry_pl_cij = zeros(Niter,1);
pl_total_cij = zeros(Niter,1);
for i = 1:Niter
    if bw_cond == "binary"
        [CIJ] = makerandCIJ_und(192,7913);
        [acc_CIJ(i), ~, asymmetry_CIJ(i)] = avgClusteringCoefficient(CIJ,left,right);
        CIJ = graph(CIJ);
    elseif bw_cond == "weighted"
        [CIJ] = shuffle_edge_weights(matrix);
        adjMatrix = full(adjacency(CIJ));
        [acc_CIJ(i), ~, asymmetry_CIJ(i)] = weighted_avgClusteringCoefficient(adjMatrix,left,right);
    end
    pl_cij = distances(CIJ);
    G_pl_cij = sum(pl_cij,1)/2/192;
    pl_right_cij = G_pl_cij(right);
    pl_left_cij = G_pl_cij(left);
    asymmetry_pl_cij(i) = (sum(pl_right_cij)-sum(pl_left_cij))/(sum(pl_right_cij)+sum(pl_left_cij));
    pl_total_cij(i) = sum(G_pl_cij);
    
end


SW = (acc_total/mean(acc_CIJ,'all'))/(pl_total/mean(pl_total_cij));
SW_asymmetry = (asymmetry_acc/mean(asymmetry_CIJ,'all'))/(asymmetry_pl/mean(asymmetry_pl_cij));

end

%%
function [plv] = PLV_func(eegData, filtSpec)
numChannels = size(eegData, 1);
trial = size(eegData, 2);
numTrials = size(eegData, 3);

bpFilt = designfilt('bandpassfir','FilterOrder',filtSpec.order, ...
    'CutoffFrequency1',filtSpec.range(1),'CutoffFrequency2',filtSpec.range(2), ...
    'SampleRate',1000);
filteredData = zeros(size(eegData));
for i = 1:numChannels
    filteredData(i,:,:) = filtfilt(bpFilt,squeeze(eegData(i,:,:)));
end
%filteredData = eegData;

angle_filteredData = zeros(size(eegData));
for channelCount = 1:numChannels
    angle_filteredData(channelCount, :, :) = angle(hilbert(filteredData(channelCount, :, :)));
end

plv = zeros(numTrials, numChannels, numChannels);

for channelCount = 1:numChannels
    for compareChannelCount = 1:numChannels
        if channelCount ~= compareChannelCount
            plv(:, channelCount, compareChannelCount) = abs(mean(squeeze(exp(1i*(angle_filteredData(channelCount,:,:) - angle_filteredData(compareChannelCount,:,:)))), 1));
        end
    end
end
end


function shuffled_graph = shuffle_edge_weights(matrix)

G = graph(matrix);
edge_list = G.Edges; % Get the list of edges and their weights
num_edges = size(edge_list, 1);

% Shuffle the weights while maintaining the edge connections
shuffled_weights = edge_list.Weight(randperm(num_edges));

% Create a new graph with the same structure but shuffled weights
shuffled_graph = graph(G.Edges.EndNodes(:, 1), G.Edges.EndNodes(:, 2), shuffled_weights);
end
