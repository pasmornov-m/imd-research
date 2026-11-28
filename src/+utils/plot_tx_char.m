function plot_tx_char(dataset_raw, dataset_tx)
% Plot AM/PM and AM/AM characteristics.
% Inputs:
%       dataset_raw - PA dataset w/o predistortion;
%       dataset_tx  - TX dataset with predistortion.
arguments
    dataset_raw {mustBeA(dataset_raw, 'dataset')}
    dataset_tx  {mustBeA(dataset_tx, 'dataset')}
end

input_power = 20 * log10(abs(dataset_raw.X)) + 30;

phase_shift_raw = rad2deg(angle(dataset_raw.y) - angle(dataset_raw.X));
phase_shift_tx  = rad2deg(angle(dataset_tx.y) - angle(dataset_tx.X));

subplot(1, 2, 1);
hold on
scatter(input_power, phase_shift_raw, '.', MarkerEdgeColor = [0 0 0], SizeData = 50);
scatter(input_power, phase_shift_tx, '.', MarkerEdgeColor = [1 0 0], SizeData = 50);

x_limit_d = ceil(min(input_power) / 10) * 10 + 15;
x_limit_u = ceil(max(input_power) / 5) * 5;
xlim([x_limit_d x_limit_u]);
xlabel("P_{вх}, дБм");

ylimit = ceil(max(abs(phase_shift_raw((phase_shift_raw > -100) & (phase_shift_raw < 100)))) / 10) * 10;
ylim([-ylimit ylimit]);
ylabel("Сдвиг фазы, град.");

grid on
grid minor
title('AM/PM');

subplot(1, 2, 2);
hold on
scatter(input_power, 20 * log10(abs(dataset_raw.y)) + 30, '.', MarkerEdgeColor = [0 0 0], SizeData = 50);
scatter(input_power, 20 * log10(abs(dataset_tx.y)) + 30, '.', MarkerEdgeColor = [1 0 0], SizeData = 50);

x_limit_d = ceil(min(input_power) / 10) * 10;
x_limit_u = ceil(max(input_power) / 5) * 5;
xlim([x_limit_d x_limit_u]);
xlabel("P_{вх}, дБм");

y_limit_d = ceil(min(20 * log10(abs(dataset_raw.y)) + 30) / 10) * 10 + 15;
y_limit_u = ceil(max(20 * log10(abs(dataset_tx.y)) + 30) / 5) * 5;
ylim([y_limit_d y_limit_u]);
ylabel("P_{вых}, дБм");

grid on
grid minor
title('AM/AM');

fontsize(14, "points");

end