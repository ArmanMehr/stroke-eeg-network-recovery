function data = read_demographic_data(pathway)
demographic_data = readtable(pathway,"VariableNamingRule","preserve");
data.lesion_site_sub = table2array(demographic_data(:,4));
data.time_poststroke = table2array(demographic_data(:,7));
data.admission_score = table2array(demographic_data(:,10));
data.discharge_score = table2array(demographic_data(:,11));
data.effective_score = (data.discharge_score-data.admission_score)./data.admission_score;
end