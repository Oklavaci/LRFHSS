clear; clc;

fprintf('LR-FHSS Payload Interleaver Tests\n');
fprintf('---------------------------------\n');

%% Parameters
Nblock = 48;   % 1 kbps mode

%% Test 1: Output length preserved
in = uint8(randi([0 1], Nblock, 1));
out = lr_fhss_payload_interleave(in, Nblock);

assert(numel(out) == numel(in), 'Length not preserved');
fprintf('Test 1 PASS: output length preserved\n');

%% Test 2: Deterministic behavior
out1 = lr_fhss_payload_interleave(in, Nblock);
out2 = lr_fhss_payload_interleave(in, Nblock);

assert(isequal(out1, out2), 'Interleaver is not deterministic');
fprintf('Test 2 PASS: deterministic behavior\n');

%% Test 3 (correct): permutation changes a generic pattern
in = uint8(mod((0:Nblock-1).', 2));   % 010101...
out = lr_fhss_payload_interleave(in, Nblock);

assert(~isequal(in, out), 'Interleaver permutation not applied');
fprintf('Test 3 PASS: permutation applied\n');

%% Test 4: Block independence
inA = uint8(randi([0 1], Nblock, 1));
inB = uint8(randi([0 1], Nblock, 1));

outA = lr_fhss_payload_interleave(inA, Nblock);
outB = lr_fhss_payload_interleave(inB, Nblock);
outAB = lr_fhss_payload_interleave([inA; inB], Nblock);

assert(isequal(outAB, [outA; outB]), ...
    'Interleaver leaks across block boundaries');
fprintf('Test 4 PASS: block independence\n');

%% Test 5: Invertibility (by explicit deinterleaving)
% Build inverse permutation
R = 6; C = 8;
perm = reshape(1:Nblock, C, R).';
perm = perm(:);
inv_perm = zeros(Nblock,1);
inv_perm(perm) = 1:Nblock;

in = uint8(randi([0 1], Nblock, 1));
out = lr_fhss_payload_interleave(in, Nblock);
recovered = out(inv_perm);

assert(isequal(in, recovered), 'Interleaver not invertible');
fprintf('Test 5 PASS: invertibility confirmed\n');

fprintf('---------------------------------\n');
fprintf('ALL INTERLEAVER TESTS PASSED ✓\n');
