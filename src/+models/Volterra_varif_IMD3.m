
function Ymod = Volterra_varif_IMD3(P, M, K, L, X1, X2, A, SW)
% Volterra_varif_IMD3
% Calculation of the output signal using a two-band nonlinear model.
%
% P, M, K, L - model parameters
% X1, X2     - input signals
% A          - model coefficients
% SW         - model configuration (1-6)
% Ymod       - modeled output signal

%% 1. Input signal preparation

x1 = [zeros(1, M-1), X1(:).'];
x2 = [zeros(1, L-1), X2(:).'];

x3 = [zeros(1, K-1), X1(:).'];
x4 = [zeros(1, K-1), X2(:).'];

% Time indices corresponding to the original implementation
timeIdx = M:length(x1)-100;

numSamples = numel(timeIdx);

% Output signal initialization
Ymod = zeros(1, numSamples, 'like', A);

% Coefficient index
coeffIdx = 0;

%% 2. Model calculation

switch SW

   %% SW = 1
   case 1

      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for k = 0:K-1
            x3_k = x3(timeIdx-k);

            for l = 0:L-1
               x2_l = x2(timeIdx-l);
               x2_conj = conj(x2_l);

               for p = 0:fix((P-3)/2)
                  for r = 0:p

                     coeffIdx = coeffIdx + 1;

                     basis = x1_m .* x3_k .* x2_conj ...
                        .* abs(x1_m).^(2*(p-r)) ...
                        .* abs(x2_l).^(2*r);

                     Ymod = Ymod + basis .* A(coeffIdx);

                  end
               end
            end
         end
      end

      %% SW = 2
   case 2

      % Third-order cross-memory terms
      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for k = 0:K-1
            x3_k = x3(timeIdx-k);

            for l = 0:L-1
               x2_conj = conj(x2(timeIdx-l));

               coeffIdx = coeffIdx + 1;

               basis = x1_m .* x3_k .* x2_conj;

               Ymod = Ymod + basis .* A(coeffIdx);
            end
         end
      end

      % Fifth-order terms with |x1|^2
      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for l = 0:L-1
            x2_conj = conj(x2(timeIdx-l));

            coeffIdx = coeffIdx + 1;

            basis = x1_m.^2 .* x2_conj .* abs(x1_m).^2;

            Ymod = Ymod + basis .* A(coeffIdx);
         end
      end

      % Fifth-order terms with |x2|^2
      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for l = 0:L-1
            x2_l = x2(timeIdx-l);

            coeffIdx = coeffIdx + 1;

            basis = x1_m.^2 .* conj(x2_l) .* abs(x2_l).^2;

            Ymod = Ymod + basis .* A(coeffIdx);
         end
      end

      %% SW = 3
   case 3

      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for l = 0:L-1
            x2_l = x2(timeIdx-l);
            x2_conj = conj(x2_l);

            for p = 0:fix((P-3)/2)
               for r = 0:p

                  coeffIdx = coeffIdx + 1;

                  basis = x1_m.^2 .* x2_conj ...
                     .* abs(x1_m).^(2*(p-r)) ...
                     .* abs(x2_l).^(2*r);

                  Ymod = Ymod + basis .* A(coeffIdx);

               end
            end
         end
      end

      %% SW = 4
   case 4

      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for k = 0:K-1
            x3_k = x3(timeIdx-k);

            for l = 0:L-1
               x2_conj = conj(x2(timeIdx-l));

               coeffIdx = coeffIdx + 1;

               basis = x1_m .* x3_k .* x2_conj;

               Ymod = Ymod + basis .* A(coeffIdx);
            end
         end
      end

      %% SW = 5
   case 5

      % Third-order cross-memory terms
      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for k = 0:K-1
            x3_k = x3(timeIdx-k);

            for l = 0:L-1
               x2_conj = conj(x2(timeIdx-l));

               coeffIdx = coeffIdx + 1;

               basis = x1_m .* x3_k .* x2_conj;

               Ymod = Ymod + basis .* A(coeffIdx);
            end
         end
      end

      % Fifth-order terms with |x1|^2
      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for l = 0:L-1
            x2_conj = conj(x2(timeIdx-l));

            for k = 0:K-1
               x3_k = x3(timeIdx-k);

               coeffIdx = coeffIdx + 1;

               basis = x1_m.^2 .* x2_conj .* abs(x3_k).^2;

               Ymod = Ymod + basis .* A(coeffIdx);
            end
         end
      end

      % Fifth-order terms with |x2|^2
      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for l = 0:L-1
            x2_conj = conj(x2(timeIdx-l));

            for k = 0:K-1
               x4_k = x4(timeIdx-k);

               coeffIdx = coeffIdx + 1;

               basis = x1_m.^2 .* x2_conj .* abs(x4_k).^2;

               Ymod = Ymod + basis .* A(coeffIdx);
            end
         end
      end

      %% SW = 6
   case 6

      % Third-order cross-memory terms
      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for k = 0:K-1
            x3_k = x3(timeIdx-k);

            for l = 0:L-1
               x2_conj = conj(x2(timeIdx-l));

               coeffIdx = coeffIdx + 1;

               basis = x1_m .* x3_k .* x2_conj;

               Ymod = Ymod + basis .* A(coeffIdx);
            end
         end
      end

      % Fifth-order terms with |x1|^2
      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for l = 0:L-1
            x2_conj = conj(x2(timeIdx-l));

            for k = 0:K-1
               x3_k = x3(timeIdx-k);

               coeffIdx = coeffIdx + 1;

               basis = x1_m.^2 .* x2_conj .* abs(x3_k).^2;

               Ymod = Ymod + basis .* A(coeffIdx);
            end
         end
      end

      % Fifth-order terms with |x2|^2
      for m = 0:M-1
         x1_m = x1(timeIdx-m);

         for l = 0:L-1
            x2_conj = conj(x2(timeIdx-l));

            for k = 0:K-1
               x4_k = x4(timeIdx-k);

               coeffIdx = coeffIdx + 1;

               basis = x1_m.^2 .* x2_conj .* abs(x4_k).^2;

               Ymod = Ymod + basis .* A(coeffIdx);
            end
         end
      end

      % Seventh-order terms with |x1|^4
      for m = 0:M-3
         x1_m = x1(timeIdx-m);

         for l = 0:L-3
            x2_conj = conj(x2(timeIdx-l));

            for k = 0:K-3
               x3_k = x3(timeIdx-k);

               coeffIdx = coeffIdx + 1;

               basis = x1_m.^2 .* x2_conj .* abs(x3_k).^4;

               Ymod = Ymod + basis .* A(coeffIdx);
            end
         end
      end

      % Seventh-order terms with |x2|^4
      for m = 0:M-3
         x1_m = x1(timeIdx-m);

         for l = 0:L-3
            x2_conj = conj(x2(timeIdx-l));

            for k = 0:K-3
               x4_k = x4(timeIdx-k);

               coeffIdx = coeffIdx + 1;

               basis = x1_m.^2 .* x2_conj .* abs(x4_k).^4;

               Ymod = Ymod + basis .* A(coeffIdx);
            end
         end
      end

   otherwise
      error('Unknown model configuration SW = %d.', SW);

end

%% 3. Coefficient consistency check

if coeffIdx ~= numel(A)
   error('Coefficient count mismatch: used %d coefficients, received %d.', ...
      coeffIdx, numel(A));
end

end
