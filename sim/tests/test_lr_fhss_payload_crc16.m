clear; clc;

fprintf('LR-FHSS CRC16 regression test\n');
fprintf('-----------------------------\n');

tests = {
    uint8([1 2 3 4 5 6 7 8]),        uint16(hex2dec('FEFA'));
    uint8([0]),                     uint16(hex2dec('0000'));
};

all_ok = true;

for i = 1:size(tests,1)
    payload  = tests{i,1};
    expected = tests{i,2};

    crc = lr_fhss_payload_crc16(payload, numel(payload));

    ok = (crc == expected);
    all_ok = all_ok && ok;

    fprintf('Test %d: CRC = 0x%04X | Expected = 0x%04X | %s\n', ...
        i, crc, expected, ternary(ok,'PASS','FAIL'));
end

fprintf('-----------------------------\n');
if all_ok
    fprintf('ALL CRC16 TESTS PASSED \n');
else
    fprintf('CRC16 TEST FAILURE \n');
end


%% helper
function s = ternary(cond, a, b)
if cond
    s = a;
else
    s = b;
end
end
