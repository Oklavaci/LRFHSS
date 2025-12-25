% LR-FHSS ETSI parameter structure (TX-side, minimal) 
% Reference: LoRaWAN® Regional Parameters RP002-1.0.4


params = struct();

% --- Region / grid ---,
params.fc              = 868e6; 
params.grid_spacing_hz = 3900;         % 3.9 kHz
params.num_phys_ch     = 35;           % 137 kHz mode
params.hopping_bw_hz   = 137e3;        % OCW

% --- Modulation ---
params.bits_per_tone   = 6;            % 64 tones
params.tone_bw_hz      = 488;          % instantaneous BW
params.hop_time_s      = 102.4e-3;       % per payload hop

% --- Coding ---
params.hdr_coding_rate = '1/2';        % header CR
params.coding_rate     = '1/3';        % payload CR 
params.bit_rate        = 162;          % bps
params.interleave_blk  = 48;           % bits

% --- Payload ---
params.payload_crc     = true;         % CRC16 enabled
params.whitening       = true;         % PN9 whitening

% --- Hopping ---
params.hop_lfsr_bits   = 9;            % internal LFSR size
params.num_hop_seq     = 384;          % ETSI (512 for FCC)

