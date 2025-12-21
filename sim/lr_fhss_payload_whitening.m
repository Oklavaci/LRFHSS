function data_out = lr_fhss_payload_whitening(data_in, data_in_bytecount, enable)
% lr_fhss_payload_whitening  Byte-wise PN9 whitening for LR-FHSS
% data_out = lr_fhss_payload_whitening(data_in, data_in_bytecount, enable)
% enable: optional, 1 = perform whitening (default), 0 = pass-through

if nargin < 2
    data_in_bytecount = numel(data_in);
end
if nargin < 3
    enable = 1;
end

data = uint8(data_in(:));
n = min(numel(data), double(data_in_bytecount));

% Fast path: pass-through when disabled
if ~logical(enable)
    data_out = data(1:n);
    return
end

data_out = zeros(n,1,'uint8');

% PN9 LFSR: x^9 + x^5 + 1
lfsr = uint16(511);   % 0x1FF

for k = 1:n
    pn_byte = uint8(0);

    for b = 1:8
        pn_bit = uint8(bitand(lfsr, 1));              % LSB output 
        pn_byte = bitor(pn_byte, bitshift(pn_bit, 8-b));

        % feedback = bit9 XOR bit5
        fb = bitxor(bitand(bitshift(lfsr,-8),1), ...
                    bitand(bitshift(lfsr,-4),1));

        % shift and insert feedback
        lfsr = bitshift(lfsr, -1);
        lfsr = bitor(lfsr, bitshift(uint16(fb),8));
    end

    data_out(k) = bitxor(data(k), pn_byte);
end
end
