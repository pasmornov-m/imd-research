function [inr_db, measured_power_db, noise_power_db] = measure_inr(signal, noise)

    % Linear power
    measured_power = mean(abs(signal).^2);
    noise_power = mean(abs(noise).^2);
    % Convert to dB
    noise_power_db = 10 * log10(noise_power);
    measured_power_db = 10 * log10(measured_power);

    signal_power = measured_power - noise_power;
    signal_power_db = 10 * log10(signal_power);

    % SNR / INR
    inr_db = signal_power_db - noise_power_db;

end