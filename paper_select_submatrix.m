function sub_mat = paper_select_submatrix(plv_matrix, subject_id, hemisphere, region, channel_map, lesion_side)

    roi = channel_map.(region);

    switch hemisphere
        case 'all'
            ch = union(roi.L, roi.R);
        case 'ipsi'
            if lesion_side(subject_id) == "L"
                ch = roi.L;
            else
                ch = roi.R;
            end
        case 'contra'
            if lesion_side(subject_id) == "L"
                ch = roi.R;
            else
                ch = roi.L;
            end
        otherwise
            error('Unknown hemisphere "%s". Use ''all'', ''ipsi'' or ''contra''.', ...
                string(hemisphere));
    end

    sub_mat = plv_matrix(ch, ch);
end
