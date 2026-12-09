function channel_map = paper_motor_channels()

    selected_ch = [7,8,9,16,17,24,42,43,44,45,50,51,52,53,63,64,65,66,...
        76,77,78,79,80,84,85,86,87,88,93,94,95,...
        115,116,124,125,132,133,163,164,165,166,167,169,170,171,...
        172,173,57,58,59,60,154,155,156,157,158,134,135,140,141,142,126,127,117,118];

    all_R_ch = [16,24,17,42,44,50,57,63,64,58,51,43,9,44,45,52,59,65,66,60,...
        53,78,77,76,87,86,85,84,95,94,93];
    all_L_ch = [7,158,118,117,116,115,172,167,157,127,126,125,124,...
        172,166,157,171,165,156,135,134,133,132,170,164,155,142,141,140,169,163];

    pmc_R_ch = [65,59,52,44,8,9,17,43,51,16,24,42,50,57,64,58];
    pmc_L_ch = [169:173,7,163:167,154:158];
    m1_R_ch  = [76:79,66,60,53,45];
    m1_L_ch  = [142,135,127,118,117,126,134,141];
    s1_R_ch  = [84:87,93,94,95];
    s1_L_ch  = [140,133,125,115,116,124,132];

    channel_map.All                 = roi_indices(selected_ch, all_R_ch, all_L_ch);
    channel_map.PremotorCortex      = roi_indices(selected_ch, pmc_R_ch, pmc_L_ch);
    channel_map.MotorCortex         = roi_indices(selected_ch, m1_R_ch, m1_L_ch);
    channel_map.SomatoSensoryCortex = roi_indices(selected_ch, s1_R_ch, s1_L_ch);
end

function roi = roi_indices(selected_ch, right_ch, left_ch)
    [~, roi.R] = ismember(right_ch, selected_ch);
    [~, roi.L] = ismember(left_ch, selected_ch);
end
