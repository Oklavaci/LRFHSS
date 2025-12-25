function freq_hz = lr_fhss_get_next_freq(hop_idx, params, f_center_hz)
%Tone offset must be added later,
freq_hz = f_center_hz ...
        + (hop_idx - (params.num_phys_ch-1)/2) * params.grid_spacing_hz;
end
