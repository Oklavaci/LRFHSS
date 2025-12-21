function digest = lr_fhss_process_params(params, payload_len_bytes)
% Compute size-related LR-FHSS parameters (TX-side)

digest = struct();

%% Payload bits
payload_bits = payload_len_bytes * 8;

if params.payload_crc
    payload_bits = payload_bits + 16;   % CRC16
end

digest.payload_bits = payload_bits;

%% FEC expansion (CR = 1/3 only)
fec_bits = payload_bits * 3;
digest.fec_bits = fec_bits;

%% Interleaving
Nblock = params.interleave_blk;
if mod(fec_bits, Nblock) ~= 0
    error('FEC bits not aligned to interleaver block size');
end

digest.num_blocks = fec_bits / Nblock;

%% Bits per hop
bits_per_hop = Nblock;
digest.bits_per_hop = bits_per_hop;

%% Number of hops
digest.num_hops = digest.num_blocks;

%% Timing
digest.symbol_time_ms = params.symbol_time_ms;
digest.time_on_air_ms = digest.num_hops * params.symbol_time_ms;

end
