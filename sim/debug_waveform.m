function tx = lr_fhss_generate_fsk_debug_waveform(frame, params, Fs)
% frame.freq_hz : absolute RF freq per hop
% frame.tone_idx: tone indices per hop
% Fs            : sample rate

Nhops = frame.num_hops;
Tsym  = params.symbol_time_ms * 1e-3;
Ns    = round(Tsym * Fs);

tx = complex([]);

% tone spacing (simple, symmetric)
Ntone = 2^params.bits_per_tone;
tone_spacing = params.tone_bw_hz / Ntone;

for k = 1:Nhops
    t = (0:Ns-1).' / Fs;

    % tone offset around hop center
    tone_offset = (double(frame.tone_idx(k)) - (Ntone-1)/2) * tone_spacing;

f = (frame.freq_hz(k) - params.fc) + tone_offset;
s = exp(1j*2*pi*f*t);


    tx = [tx; s]; %#ok<AGROW>
end
end
