clear; clc;

fprintf('LR-FHSS Frame Builder Test\n');
fprintf('--------------------------\n');

fullpath = which('lr_fhss_params.m');   
run(fullpath);
%% Test payload (64 bits = 8 bytes)
payload_bits  = repmat([1 0], 1, 32).';
payload_bytes = uint8(reshape(payload_bits,8,[]).');
payload_bytes = bi2de(payload_bytes,'left-msb');

hop_sequence_id = 17;

%% Build frame
frame = lr_fhss_build_frame(params, hop_sequence_id, payload_bytes);

%% Test 1: Required fields exist
assert(isfield(frame,'tone_idx'), 'Missing tone_idx');
assert(isfield(frame,'hop_idx'),  'Missing hop_idx');
assert(isfield(frame,'freq_hz'),  'Missing freq_hz');
assert(isfield(frame,'num_hops'), 'Missing num_hops');
fprintf('Test 1 PASS: frame fields exist\n');

%% Test 2: Length consistency
assert(frame.num_hops == numel(frame.tone_idx), 'Tone count mismatch');
assert(frame.num_hops == numel(frame.hop_idx),  'Hop count mismatch');
assert(frame.num_hops == numel(frame.freq_hz),  'Freq count mismatch');
fprintf('Test 2 PASS: lengths consistent\n');

%% Test 3: Hop index range
assert(all(frame.hop_idx >= 0 & frame.hop_idx < params.num_phys_ch), ...
    'Hop index out of range');
fprintf('Test 3 PASS: hop indices valid\n');

%% Test 4: Frequency grid alignment
df = frame.freq_hz - params.fc;
assert(all(mod(df, params.grid_spacing_hz) == 0), ...
    'Frequencies not on grid');
fprintf('Test 4 PASS: frequencies on grid\n');

%% Test 5: Determinism
frame2 = lr_fhss_build_frame(params, hop_sequence_id, payload_bytes);
assert(isequal(frame.tone_idx, frame2.tone_idx), 'Tone mapping not deterministic');
assert(isequal(frame.hop_idx,  frame2.hop_idx),  'Hop sequence not deterministic');
fprintf('Test 5 PASS: deterministic behavior\n');

fprintf('--------------------------\n');
fprintf('FRAME BUILDER TEST PASSED ✓\n');
