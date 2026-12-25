function X = build_regressor(x1, x2, P, M, K)
% BUILD_REGRESSOR
%
% Implements:
%
% phi(p,m,k,r,n) =
%   x1(n-m)^(p+1) * conj(x2(n-m))^p *
%   |x1(n-m)|^(2*(k-r)) *
%   |x2(n-m)|^(2*r)
%
% P        : maximum power, p = 1:P
% M        : maximum memory delay, m = 0:M
% K        : maximum nonlinearity parameter
%
% X        : regression matrix

x1 = x1(:);
x2 = x2(:);

m_values = 0:M;
p_values = 1:P;
L = numel(x1);

assert(numel(x2) == L, 'x1 and x2 must have equal lengths.');
assert(all(p_values >= 0 & p_values <= K + 1), 'Each p must satisfy 1 <= p <= K+1.');
assert(M < L, 'Memory depth must be smaller than signal length.');

num_coeffs = 0;

for p = p_values
    q = K - p + 1;

    % Number of (k,r) combinations:
    num_kr = (q + 1) * (q + 2) / 2;

    num_coeffs = num_coeffs + numel(m_values) * num_kr;
end

X = complex(zeros(L, num_coeffs));

col = 0;

for p = p_values

    for m = m_values

        rows = (m + 1):L;

        a = x1(rows - m);
        b = x2(rows - m);

        for k = 0:(K - p + 1)
            for r = 0:k
                col = col + 1;

                phi = ...
                    a.^(p + 1) .* ...
                    conj(b).^p .* ...
                    abs(a).^(2 * (k - r)) .* ...
                    abs(b).^(2 * r);

                X(rows, col) = phi;

            end
        end
    end
end
end
