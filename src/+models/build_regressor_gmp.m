function X = build_regressor_gmp(x1, x2, A, B, C)
% BUILD_REGRESSOR_IMD3_GMP
%
% IMD3-oriented GMP regression matrix.
%
% Target frequency: 2*f1 - f2
%
% Base nonlinear interaction:
%   z3(n) = x1(n)^2 * conj(x2(n))
%
% Group A: Memoryless terms
%
%   phi_A(a,b,n) =
%       z3(n) * |x1(n)|^(2*a) * |x2(n)|^(2*b)
%
% Group B: Lagging envelope terms
%
%   phi_B(a,b,c,d,m,n) =
%       z3(n) *
%       |x1(n)|^(2*a) * |x2(n)|^(2*b) *
%       |x1(n-m)|^(2*c) * |x2(n-m)|^(2*d)
%
% Group C: Leading envelope terms
%
%   phi_C(a,b,c,d,m,n) =
%       z3(n-m) *
%       |x1(n)|^(2*a) * |x2(n)|^(2*b) *
%       |x1(n-m)|^(2*c) * |x2(n-m)|^(2*d)
%
% Parameters:
%
% A.a_max : maximum current x1 envelope exponent index
% A.b_max : maximum current x2 envelope exponent index
%
% B.a_max : maximum current x1 envelope exponent index
% B.b_max : maximum current x2 envelope exponent index
% B.c_max : maximum delayed x1 envelope exponent index
% B.d_max : maximum delayed x2 envelope exponent index
% B.M     : maximum memory delay
%
% C.a_max : maximum current x1 envelope exponent index
% C.b_max : maximum current x2 envelope exponent index
% C.c_max : maximum delayed x1 envelope exponent index
% C.d_max : maximum delayed x2 envelope exponent index
% C.M     : maximum memory delay
%
% All exponent indices start at zero.
%
% Example:
%
% A = struct('a_max', 2, 'b_max', 2);
% B = struct('a_max', 1, 'b_max', 1, ...
%            'c_max', 1, 'd_max', 1, 'M', 5);
% C = struct('a_max', 1, 'b_max', 1, ...
%            'c_max', 1, 'd_max', 1, 'M', 5);
%
% X = build_regressor_imd3_gmp(x1, x2, A, B, C);
%
% Output:
%   X : regression matrix, one column per nonlinear basis function.

x1 = x1(:);
x2 = x2(:);

L = numel(x1);

assert(numel(x2) == L, ...
    'x1 and x2 must have equal lengths.');

% Validate configuration
validate_group_A(A);
validate_group_BC(B, 'B');
validate_group_BC(C, 'C');

% Number of coefficients
num_A = 0;
num_B = 0;
num_C = 0;

if ~isempty(A)
    num_A = (A.a_max + 1) * (A.b_max + 1);
end

if ~isempty(B)
    num_B = (B.a_max + 1) * (B.b_max + 1) * ...
        (B.c_max + 1) * (B.d_max + 1) * B.M;
end

if ~isempty(C)
    num_C = (C.a_max + 1) * (C.b_max + 1) * ...
        (C.c_max + 1) * (C.d_max + 1) * C.M;
end

num_coeffs = num_A + num_B + num_C;

X = complex(zeros(L, num_coeffs));

col = 0;

% Base IMD3 interaction

z3 = x1.^2 .* conj(x2);

p1 = abs(x1).^2;
p2 = abs(x2).^2;

% Group A: Memoryless terms

if ~isempty(A)

    for a = 0:A.a_max
        for b = 0:A.b_max

            col = col + 1;

            phi = z3 .* ...
                p1.^a .* ...
                p2.^b;

            X(:, col) = phi;

        end
    end
end

% Group B: Lagging envelope terms

if ~isempty(B)

    for m = 1:B.M

        rows = (m + 1):L;

        z = z3(rows);

        p1_now = p1(rows);
        p2_now = p2(rows);

        p1_delayed = p1(rows - m);
        p2_delayed = p2(rows - m);

        for a = 0:B.a_max
            for b = 0:B.b_max
                for c = 0:B.c_max
                    for d = 0:B.d_max

                        col = col + 1;

                        phi = z .* ...
                            p1_now.^a .* ...
                            p2_now.^b .* ...
                            p1_delayed.^c .* ...
                            p2_delayed.^d;

                        X(rows, col) = phi;

                    end
                end
            end
        end
    end
end

% Group C: Leading envelope terms

if ~isempty(C)

    for m = 1:C.M

        rows = (m + 1):L;

        z_delayed = z3(rows - m);

        p1_now = p1(rows);
        p2_now = p2(rows);

        p1_delayed = p1(rows - m);
        p2_delayed = p2(rows - m);

        for a = 0:C.a_max
            for b = 0:C.b_max
                for c = 0:C.c_max
                    for d = 0:C.d_max

                        col = col + 1;

                        phi = z_delayed .* ...
                            p1_now.^a .* ...
                            p2_now.^b .* ...
                            p1_delayed.^c .* ...
                            p2_delayed.^d;

                        X(rows, col) = phi;

                    end
                end
            end
        end
    end
end

assert(col == num_coeffs, ...
    'Unexpected number of generated regressors.');

end

%%

% Validation functions

function validate_group_A(S)

if isempty(S)
    return;
end

required = {'a_max', 'b_max'};

for k = 1:numel(required)
    assert(isfield(S, required{k}), ...
        'Group A must contain field %s.', required{k});
end

assert(S.a_max >= 0 && S.a_max == floor(S.a_max));
assert(S.b_max >= 0 && S.b_max == floor(S.b_max));

end

%%

function validate_group_BC(S, name)

if isempty(S)
    return;
end

required = {'a_max', 'b_max', 'c_max', 'd_max', 'M'};

for k = 1:numel(required)
    assert(isfield(S, required{k}), ...
        'Group %s must contain field %s.', name, required{k});
end

fields = {'a_max', 'b_max', 'c_max', 'd_max', 'M'};

for k = 1:numel(fields)
    value = S.(fields{k});

    assert(value >= 0 && value == floor(value), ...
        'Group %s: %s must be a non-negative integer.', ...
        name, fields{k});
end

end