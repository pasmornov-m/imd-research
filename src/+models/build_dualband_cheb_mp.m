function X = build_dualband_cheb_mp(x1, x2, S, L1, L2, Q1, Q2)

x1 = x1(:);
x2 = x2(:);

N = numel(x1);

assert(numel(x2) == N, 'x1 and x2 must have equal lengths.');

assert(S < N && L1 < N && L2 < N, 'Memory depths must be smaller than signal length.');

% Normalized power mapped to [-1, 1].
% Assumes max(abs(x1)) and max(abs(x2)) <= 1.
z1 = 2 * abs(x1).^2 - 1;
z2 = 2 * abs(x2).^2 - 1;

% Precompute Chebyshev polynomials.
T1 = chebyshev_matrix(z1, Q1);
T2 = chebyshev_matrix(z2, Q2);

% Number of coefficients for one complex-signal delay.
num_per_s = 1 + Q1 * (L1 + 1) + Q2 * (L2 + 1) + Q1 * Q2 * (L1 + 1) * (L2 + 1);

num_coeffs = (S + 1) * num_per_s;

X = complex(zeros(N, num_coeffs));

% Columns in X:
% [s, l1, l2, i, j]

col = 0;

for s = 0:S

    % Basic phase-aligned term: T0(z1) * T0(z2)

    rows = (s + 1):N;

    a = x1(rows - s);
    b = x2(rows - s);

    col = col + 1;

    X(rows, col) = a.^2 .* conj(b);

    % First-band envelope terms: i > 0, j = 0

    for i = 1:Q1
        for l1 = 0:L1

            rows = (max(s, l1) + 1):N;

            a = x1(rows - s);
            b = x2(rows - s);

            envelope = T1(rows - l1, i + 1);

            col = col + 1;

            X(rows, col) = a.^2 .* conj(b) .* envelope;

        end
    end

    % Second-band envelope terms: i = 0, j > 0

    for j = 1:Q2
        for l2 = 0:L2

            rows = (max(s, l2) + 1):N;

            a = x1(rows - s);
            b = x2(rows - s);

            envelope = T2(rows - l2, j + 1);

            col = col + 1;

            X(rows, col) = a.^2 .* conj(b) .* envelope;

        end
    end

    % Cross-band envelope terms: i > 0, j > 0

    for i = 1:Q1
        for j = 1:Q2

            for l1 = 0:L1
                for l2 = 0:L2

                    max_delay = max([s, l1, l2]);

                    rows = (max_delay + 1):N;

                    a = x1(rows - s);
                    b = x2(rows - s);

                    env1 = T1(rows - l1, i + 1);
                    env2 = T2(rows - l2, j + 1);

                    col = col + 1;

                    X(rows, col) = a.^2 .* conj(b) .* env1 .* env2;

                end
            end
        end
    end
end

assert(col == num_coeffs, 'Unexpected number of generated coefficients.');

end

%%

function T = chebyshev_matrix(z, Q)

N = numel(z);

T = zeros(N, Q + 1);

T(:, 1) = 1;

if Q >= 1
    T(:, 2) = z;
end

for q = 2:Q
    T(:, q + 1) = 2 * z .* T(:, q) - T(:, q - 1);
end

end