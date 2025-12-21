clear; clc;

fprintf('LR-FHSS Hopping Tests\n');
fprintf('----------------------\n');

fullpath = which('lr_fhss_params.m');   
run(fullpath);
%% Setup
hop_sequence_id = 123;      % arbitrary valid ID
Nhops = 50;                % test first 50 hops

[hop_params, lfsr] = lr_fhss_get_hop_params(params, hop_sequence_id);

hop_idx = zeros(Nhops,1);
freqs   = zeros(Nhops,1);

%% Generate hops
for k = 1:Nhops
    [hop_idx(k), lfsr] = lr_fhss_get_next_state(lfsr, params);
    freqs(k) = lr_fhss_get_next_freq(hop_idx(k), params, params.fc);
end

%% Test 1: Range check (hop index)
assert(all(hop_idx >= 0 & hop_idx < params.num_phys_ch), ...
    'Hop index out of range');
fprintf('Test 1 PASS: hop indices in valid range\n');

%% Test 2: Frequency grid alignment
df = freqs - params.fc;
assert(all(mod(df, params.grid_spacing_hz) == 0), ...
    'Frequencies not aligned to grid');
fprintf('Test 2 PASS: frequencies aligned to grid\n');

%% Test 3: Determinism
[~, lfsr2] = lr_fhss_get_hop_params(params, hop_sequence_id);
hop_idx2 = zeros(Nhops,1);
for k = 1:Nhops
    [hop_idx2(k), lfsr2] = lr_fhss_get_next_state(lfsr2, params);
end

assert(isequal(hop_idx, hop_idx2), 'Non-deterministic hop sequence');
fprintf('Test 3 PASS: deterministic hopping\n');

%% Test 4: Non-constant hopping
assert(numel(unique(hop_idx)) > 1, 'Hop sequence is constant');
fprintf('Test 4 PASS: non-trivial hopping sequence\n');

fprintf('----------------------\n');
fprintf('ALL HOPPING TESTS PASSED ✓\n');
