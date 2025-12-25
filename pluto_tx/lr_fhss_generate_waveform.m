function tx = lr_fhss_generate_waveform(frame, params, Fs)
% Continuous-phase LR-FHSS-like waveform for SDR
% - One tone per hop (selected by tone_idx), FHSS across hop freqs
% - Continuous phase across hops
% - Gaussian-smoothed frequency transitions to avoid hard spectral splatter

Nhops = frame.num_hops;

Thop = frame.T_hop;                 % MUST be 102.4e-3 for payload
Ns   = round(Thop * Fs);
tHop = (0:Ns-1).' / Fs;

% --- Tone spacing: keep your mapping but make it narrowband-ish ---
Ntone = 2^params.bits_per_tone;

% LR-FHSS instantaneous BW ~488 Hz; keep tones within that "instantaneous" region
% Practical engineering choice: spread tones across ~488 Hz (or a bit less)
instBW = 488;                 % Hz (per RP)
tone_spacing = instBW / Ntone; % Hz

% --- Transition smoothing (Gaussian) ---
% Smooth frequency steps over a short window to reduce splatter
Ttrans = min(2e-3, 0.05*Thop);   % 2 ms or 5% of hop, whichever smaller
Ntrans = max(8, round(Ttrans*Fs));
g = gausswin(2*Ntrans+1);
g = g / sum(g);

tx = complex(zeros(Nhops*Ns,1));

% Continuous phase accumulator
phi = 0;

% Track previous hop frequency (baseband)
f_prev = 0;

for k = 1:Nhops

    % tone offset around hop center (baseband)
    tone_offset = (double(frame.tone_idx(k)) - (Ntone-1)/2) * tone_spacing;

    % hop center frequency relative to params.fc (baseband)
    f_hop = (frame.freq_hz(k) - params.fc) + tone_offset;

    % Build instantaneous frequency vector for this hop with smooth start
    f_inst = f_hop * ones(Ns,1);

    if k == 1
        % first hop: no smoothing needed
    else
        % Smooth transition from f_prev -> f_hop at hop start
        ramp = linspace(f_prev, f_hop, Ntrans).';
        f_inst(1:Ntrans) = ramp;
        % Additional Gaussian smoothing on the ramp region (optional but helps)
        f_inst(1:2*Ntrans+1) = conv(f_inst(1:2*Ntrans+1), g, 'same');
    end

    % Integrate frequency to phase (continuous phase)
    % phi[n] = phi + 2*pi*sum_{m< n} f_inst[m]/Fs
    dphi = 2*pi * cumsum(f_inst) / Fs;
    s = exp(1j*(phi + dphi));

    % update phi for next hop (end phase)
    phi = angle(s(end));    % keep bounded
    f_prev = f_hop;

    idx0 = (k-1)*Ns + 1;
    tx(idx0:idx0+Ns-1) = s;
end

% Normalize for SDR headroom
tx = tx / max(abs(tx)+eps) * 0.7;
end
