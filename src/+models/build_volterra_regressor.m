function [X, sample_idx] = build_volterra_regressor( ...
    X1, X2, P, M, K, L, SW, tail_guard)
% BUILD_VOLTERRA_REGRESSOR
% Construct nonlinear Volterra regression matrix for dual-band IMD3.
%
% X1, X2     - input signals
% P          - maximum nonlinear polynomial order
% M          - memory depth of X1
% K          - memory depth of delayed X1/X2
% L          - memory depth of X2
% SW         - model structure selector (1...6)
% tail_guard - number of excluded samples at the signal end
%
% X          - complex regression matrix
%
% No coefficient estimation is performed.

%% 1. Input preparation

X1 = X1(:);
X2 = X2(:);

if nargin < 8 || isempty(tail_guard)
    tail_guard = 100;
end

assert(numel(X1) == numel(X2), ...
    'X1 and X2 must have equal lengths.');

assert(all([P M K L tail_guard] == fix([P M K L tail_guard])) && ...
    P >= 1 && all([M K L] >= 1) && tail_guard >= 0, ...
    'P, M, K, L and tail_guard must be valid integers.');

assert(ismember(SW, 1:6), ...
    'SW must be an integer from 1 to 6.');

N = numel(X1);

assert(tail_guard < N, ...
    'tail_guard must be smaller than signal length.');

%% 2. Signal padding and temporal alignment

maxDelay = max([M, K, L]) - 1;

x1 = [zeros(maxDelay,1); X1];
x3 = [zeros(maxDelay,1); X1];

x2 = [zeros(maxDelay,1); X2];
x4 = [zeros(maxDelay,1); X2];

% Each row corresponds to the original signal sample
% with the same index.

numRows = N - tail_guard;

n = maxDelay + (1:numRows).';

%% 3. Number of regression coefficients

numPR = max(floor((P-3)/2) + 1, 0);
numPoly = numPR * (numPR + 1) / 2;

switch SW

    case 1
        numCols = M*K*L*numPoly;

    case 2
        numCols = M*K*L + 2*M*L;

    case 3
        numCols = M*L*numPoly;

    case 4
        numCols = M*K*L;

    case 5
        numCols = M*K*L + 2*M*L*K;

    case 6
        numCols = M*K*L + 2*M*L*K + ...
            2*max(M-2,0)*max(L-2,0)*max(K-2,0);

end

%% 4. Regression matrix allocation

X = complex(zeros(numRows, numCols));

col = 0;

%% 5. Regression matrix construction

switch SW

    % =========================================================
    % SW = 1
    % =========================================================
    case 1

        for m = 0:M-1

            a = x1(n-m);

            for k = 0:K-1

                c = x3(n-k);

                for l = 0:L-1

                    b = x2(n-l);

                    base = a .* c .* conj(b);

                    absA2 = abs(a).^2;
                    absB2 = abs(b).^2;

                    for p = 0:numPR-1
                        for r = 0:p

                            col = col + 1;

                            X(:,col) = base .* ...
                                absA2.^(p-r) .* ...
                                absB2.^r;

                        end
                    end
                end
            end
        end

    % =========================================================
    % SW = 2
    % =========================================================
    case 2

        for m = 0:M-1

            a = x1(n-m);

            for k = 0:K-1

                c = x3(n-k);

                for l = 0:L-1

                    b = x2(n-l);

                    col = col + 1;
                    X(:,col) = a .* c .* conj(b);

                end
            end
        end

        for m = 0:M-1

            a = x1(n-m);
            a2 = a.^2;

            for l = 0:L-1

                b = x2(n-l);

                col = col + 1;
                X(:,col) = a2 .* conj(b) .* abs(a).^2;

            end
        end

        for m = 0:M-1

            a2 = x1(n-m).^2;

            for l = 0:L-1

                b = x2(n-l);

                col = col + 1;
                X(:,col) = a2 .* conj(b) .* abs(b).^2;

            end
        end

    % =========================================================
    % SW = 3
    % =========================================================
    case 3

        for m = 0:M-1

            a2 = x1(n-m).^2;

            for l = 0:L-1

                b = x2(n-l);

                base = a2 .* conj(b);

                absA2 = abs(x1(n-m)).^2;
                absB2 = abs(b).^2;

                for p = 0:numPR-1
                    for r = 0:p

                        col = col + 1;

                        X(:,col) = base .* ...
                            absA2.^(p-r) .* ...
                            absB2.^r;

                    end
                end
            end
        end

    % =========================================================
    % SW = 4
    % =========================================================
    case 4

        for m = 0:M-1

            a = x1(n-m);

            for k = 0:K-1

                c = x3(n-k);

                for l = 0:L-1

                    b = x2(n-l);

                    col = col + 1;
                    X(:,col) = a .* c .* conj(b);

                end
            end
        end

    % =========================================================
    % SW = 5
    % =========================================================
    case 5

        % Third-order terms

        for m = 0:M-1

            a = x1(n-m);

            for k = 0:K-1

                c = x3(n-k);

                for l = 0:L-1

                    b = x2(n-l);

                    col = col + 1;
                    X(:,col) = a .* c .* conj(b);

                end
            end
        end

        % Fifth-order terms: |X1 delayed by k|^2

        for m = 0:M-1

            a2 = x1(n-m).^2;

            for l = 0:L-1

                b = x2(n-l);

                for k = 0:K-1

                    c = x3(n-k);

                    col = col + 1;
                    X(:,col) = a2 .* conj(b) .* abs(c).^2;

                end
            end
        end

        % Fifth-order terms: |X2 delayed by k|^2

        for m = 0:M-1

            a2 = x1(n-m).^2;

            for l = 0:L-1

                b = x2(n-l);

                for k = 0:K-1

                    c = x4(n-k);

                    col = col + 1;
                    X(:,col) = a2 .* conj(b) .* abs(c).^2;

                end
            end
        end

    % =========================================================
    % SW = 6
    % =========================================================
    case 6

        % Third-order terms

        for m = 0:M-1

            a = x1(n-m);

            for k = 0:K-1

                c = x3(n-k);

                for l = 0:L-1

                    b = x2(n-l);

                    col = col + 1;
                    X(:,col) = a .* c .* conj(b);

                end
            end
        end

        % Fifth-order terms: |X1 delayed by k|^2

        for m = 0:M-1

            a2 = x1(n-m).^2;

            for l = 0:L-1

                b = x2(n-l);

                for k = 0:K-1

                    c = x3(n-k);

                    col = col + 1;
                    X(:,col) = a2 .* conj(b) .* abs(c).^2;

                end
            end
        end

        % Fifth-order terms: |X2 delayed by k|^2

        for m = 0:M-1

            a2 = x1(n-m).^2;

            for l = 0:L-1

                b = x2(n-l);

                for k = 0:K-1

                    c = x4(n-k);

                    col = col + 1;
                    X(:,col) = a2 .* conj(b) .* abs(c).^2;

                end
            end
        end

        % Seventh-order terms: |X1 delayed by k|^4

        for m = 0:M-3

            a2 = x1(n-m).^2;

            for l = 0:L-3

                b = x2(n-l);

                for k = 0:K-3

                    c = x3(n-k);

                    col = col + 1;
                    X(:,col) = a2 .* conj(b) .* abs(c).^4;

                end
            end
        end

        % Seventh-order terms: |X2 delayed by k|^4

        for m = 0:M-3

            a2 = x1(n-m).^2;

            for l = 0:L-3

                b = x2(n-l);

                for k = 0:K-3

                    c = x4(n-k);

                    col = col + 1;
                    X(:,col) = a2 .* conj(b) .* abs(c).^4;

                end
            end
        end

end

%% 6. Dimension validation

assert(col == numCols, ...
    'Regression matrix column count mismatch.');

sample_idx = n - (M-1);

end
