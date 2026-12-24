function Ymod = Volterra_varif_IMD3(P,M,K,L,X1,X2,A, SW)
% K - ������� ������������ ��������, � - ������� ������, � - ������ ������� ��������, Y - ������ �������� ��������
x1=[zeros(1,M-1) X1.'];
x2=[zeros(1,L-1) X2.'];
x3=[zeros(1,K-1) X1.'];
x4=[zeros(1,K-1) X2.'];
for n = M:length(x1)-100

   switch SW
      case 1
         ii = 0;
         sum3 = 0;
         for m = 0:M-1
            for k = 0:K-1
               for l = 0:L-1
                  for p = 0:fix((P-3)/2)
                     for r = 0:p
                        ii = ii+1;
                        Xvar = x1(n-m)*x3(n-k) * conj(x2(n-l))*abs(x1(n-m))^(2*(p-r)).* abs(x2(n-l))^(2*r);
                        sum3 = sum3 + Xvar*A(ii);
                     end
                  end
               end
            end
         end
         Ymod(n-M+1) =  sum3;
      case 2
         ii = 0;
         sum3 = 0;
         for m = 0:M-1
            for k = 0:K-1
               for l = 0:L-1
                  ii = ii+1;
                  Xvar = x1(n-m)*x3(n-k) * conj(x2(n-l));
                  sum3 = sum3 + Xvar*A(ii);
               end
            end
         end
         sum1 = 0;
         for m = 0:M-1
            for l = 0:L-1
               ii = ii+1;
               Xvar = x1(n-m)*x1(n-m) * conj(x2(n-l))*abs(x1(n-m))^2;
               sum1 = sum1 + Xvar*A(ii);
            end
         end
         sum2 = 0;
         for m = 0:M-1
            for l = 0:L-1
               ii = ii+1;
               Xvar = x1(n-m)*x1(n-m) * conj(x2(n-l))*abs(x2(n-l))^2;
               sum2 = sum2 + Xvar*A(ii);
            end
         end
         Ymod(n-M+1) =  sum3 + sum1 + sum2;
      case 3
         ii = 0;
         sum3 = 0;
         for m = 0:M-1
            for l = 0:L-1
               for p = 0:fix((P-3)/2)
                  for r = 0:p
                     ii = ii+1;
                     Xvar = x1(n-m)^2 * conj(x2(n-l))*abs(x1(n-m))^(2*(p-r)) .* abs(x2(n-l))^(2*r);
                     sum3 = sum3 + Xvar*A(ii);
                  end
               end
            end
         end
         Ymod(n-M+1) =  sum3;
      case 4
         ii = 0;
         sum3 = 0;
         for m = 0:M-1
            for k = 0:K-1
               for l = 0:L-1
                  ii = ii+1;
                  Xvar = x1(n-m)*x3(n-k) * conj(x2(n-l));
                  sum3 = sum3 + Xvar*A(ii);
               end
            end
         end
         Ymod(n-M+1) =  sum3;
      case 5
         ii = 0;
         sum3 = 0;
         for m = 0:M-1
            for k = 0:K-1
               for l = 0:L-1
                  ii = ii+1;
                  Xvar = x1(n-m)*x3(n-k) * conj(x2(n-l));
                  sum3 = sum3 + Xvar*A(ii);
               end
            end
         end
         sum1 = 0;
         for m = 0:M-1
            for l = 0:L-1
               for k = 0:K-1
                  ii = ii+1;
                  Xvar = x1(n-m)*x1(n-m) * conj(x2(n-l))*abs(x3(n-k))^2;
                  sum1 = sum1 + Xvar*A(ii);
               end
            end
         end
         sum2 = 0;
         for m = 0:M-1
            for l = 0:L-1
               for k = 0:K-1
                  ii = ii+1;
                  Xvar = x1(n-m)*x1(n-m) * conj(x2(n-l))*abs(x4(n-k))^2;
                  sum2 = sum2 + Xvar*A(ii);
               end
            end
         end
         Ymod(n-M+1) =  sum3 + sum2 + sum1;
      case 6
         ii = 0;
         sum3 = 0;
         for m = 0:M-1
            for k = 0:K-1
               for l = 0:L-1
                  ii = ii+1;
                  Xvar = x1(n-m)*x3(n-k) * conj(x2(n-l));
                  sum3 = sum3 + Xvar*A(ii);
               end
            end
         end
         sum1 = 0;
         for m = 0:M-1
            for l = 0:L-1
               for k = 0:K-1
                  ii = ii+1;
                  Xvar = x1(n-m)*x1(n-m) * conj(x2(n-l))*abs(x3(n-k))^2;
                  sum1 = sum1 + Xvar*A(ii);
               end
            end
         end
         sum2 = 0;
         for m = 0:M-1
            for l = 0:L-1
               for k = 0:K-1
                  ii = ii+1;
                  Xvar = x1(n-m)*x1(n-m) * conj(x2(n-l))*abs(x4(n-k))^2;
                  sum2 = sum2 + Xvar*A(ii);
               end
            end
         end
         sum4 = 0;
         for m = 0:M-3
            for l = 0:L-3
               for k = 0:K-3
                  ii = ii+1;
                  Xvar = x1(n-m)*x1(n-m) * conj(x2(n-l))*abs(x3(n-k))^4;
                  sum4 = sum4 + Xvar*A(ii);
               end
            end
         end
         sum5 = 0;
         for m = 0:M-3
            for l = 0:L-3
               for k = 0:K-3
                  ii = ii+1;
                  Xvar = x1(n-m)*x1(n-m) * conj(x2(n-l))*abs(x4(n-k))^4;
                  sum5 = sum5 + Xvar*A(ii);
               end
            end
         end
         Ymod(n-M+1) =  sum3 + sum2 + sum1+ sum4 + sum5;
   end

end