function Hd = LPF(Fs,Fpass,Fstop,Apass,Astop)
%  |H(f)|, дБ
%  0 ┤  ╭─╮   ╭─╮   ╭─╮                          ← |H| = 1 (0 дБ)
%    │ ╱   ╲ ╱   ╲ ╱   ╲
% -Ap┤╱─────╲─────╲─────╲───────────────────────  ← нижняя граница пульсаций
%    │                   ╲
%    │                    ╲
%    │                     ╲   ← переходная полоса
%    │                      ╲
% -As┤                       ╲───────────────────  ← уровень подавления
%    │                        ╲
%    │                         ╲
%    └──────┬───────────┬───────┬──────────────► f
%         Fpass       Fstop
%
%    |←─── полоса ───→|←─ пере-→|←── полоса ──→|
%         пропускания    ходная     задерживания
Dpass = (10^(Apass/20) - 1) / (10^(Apass/20) + 1);
Dstop = 10^(-Astop/20);
dens = 20;
% Calculate the order from the parameters using FIRPMORD.
[N, Fo, Ao, W] = firpmord([Fpass, Fstop]/(Fs/2), [1 0], [Dpass, Dstop]);
% Calculate the coefficients using the FIRPM function.
b  = firpm(N, Fo, Ao, W, {dens});
Hd = dfilt.dffir(b);
