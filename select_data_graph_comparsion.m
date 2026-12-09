function data = select_data_graph_comparsion(data_raw,i,k,s,L_selected_ch, ...
    R_selected_ch,L_PremotorCortex_idx,R_PremotorCortex_idx,L_MotorCortex_idx, ...
    R_MotorCortex_idx,L_SomatoSensoryCortex_idx,R_SomatoSensoryCortex_idx, ...
    lesion_site_himisphier)

if k == 1
    if s == 1
        ch_idx = [L_selected_ch,R_selected_ch];
    elseif s == 2
        ch_idx = [L_PremotorCortex_idx,R_PremotorCortex_idx];
    elseif s == 3
        ch_idx = [L_MotorCortex_idx,R_MotorCortex_idx];
    elseif s == 4
        ch_idx = [L_SomatoSensoryCortex_idx,...
            R_SomatoSensoryCortex_idx];
    end
    data = data_raw(ch_idx,ch_idx);
elseif k == 2
    if strcmp(lesion_site_himisphier(i),'L')
        if s == 1
            data = data_raw(L_selected_ch,L_selected_ch);
        elseif s == 2
            data = data_raw(L_PremotorCortex_idx,L_PremotorCortex_idx);
        elseif s == 3
            data = data_raw(L_MotorCortex_idx,L_MotorCortex_idx);
        elseif s == 4
            data = data_raw(L_SomatoSensoryCortex_idx, ...
                L_SomatoSensoryCortex_idx);
        end
    else
        if s == 1
            data = data_raw(R_selected_ch,R_selected_ch);
        elseif s == 2
            data = data_raw(R_PremotorCortex_idx, ...
                R_PremotorCortex_idx);
        elseif s == 3
            data = data_raw(R_MotorCortex_idx, ...
                R_MotorCortex_idx);
        elseif s == 4
            data = data_raw(R_SomatoSensoryCortex_idx, ...
                R_SomatoSensoryCortex_idx);
        end

    end
elseif k == 3
    if strcmp(lesion_site_himisphier(i),'L')
        if s == 1
            data = data_raw(R_selected_ch,R_selected_ch);
        elseif s == 2
            data = data_raw(R_PremotorCortex_idx, ...
                R_PremotorCortex_idx);
        elseif s == 3
            data = data_raw(R_MotorCortex_idx, ...
                R_MotorCortex_idx);
        elseif s == 4
            data = data_raw(R_SomatoSensoryCortex_idx, ...
                R_SomatoSensoryCortex_idx);
        end
    else
        if s == 1
            data = data_raw(L_selected_ch,L_selected_ch);
        elseif s == 2
            data = data_raw(L_PremotorCortex_idx, ...
                L_PremotorCortex_idx);
        elseif s == 3
            data = data_raw(L_MotorCortex_idx, ...
                L_MotorCortex_idx);
        elseif s == 4
            data = data_raw(L_SomatoSensoryCortex_idx, ...
                L_SomatoSensoryCortex_idx);
        end
    end
end