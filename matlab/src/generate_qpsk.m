function X = generate_qpsk(N, M, A)
% GENERATE_QPSK Generate N x M equiprobable QPSK symbols of amplitude A.
%   Constellation: A * exp(1j * (pi/4 + m*pi/2)), m = 0, 1, 2, 3.

    constellation = A * exp(1j * (pi/4 + (0:3) * pi/2));
    idx = randi(4, N, M);
    X = constellation(idx);
end
