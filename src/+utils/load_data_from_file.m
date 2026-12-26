function data = load_data_from_file(filename)
% load_data_from_file Загрузка данных
%
% Входные аргументы:
%   filename  - имя датасета без расширения .mat
%
% Выход:
%   data - структура с параметрами датасета:
%       f_1, f_2
%       fs
%       f_1_offset, f_2_offset
%       f_pass, f_stop
%       stopband_attenuation
%       use_shift_and_filter
%       pa_output, waveform_1, waveform_2
%       options (если присутствует)
%       RX (для Info_RX)

    base_path = "../data/";
    filename = string(filename);
    file_path = fullfile(base_path, char(filename + ".mat"));

    % Инициализация выходной структуры
    data = struct();

    switch filename

        case "lna_lte_data_20_40"
            data.f_1 = 5e6;
            data.f_2 = 5e6;
            data.fs = 245.76e6;
            data.f_1_offset = 20e6;
            data.f_2_offset = 40e6;
            data.f_pass = 7.5e6;
            data.f_stop = 9e6;
            data.stopband_attenuation = 80;
            data.use_shift_and_filter = true;

            values = {"options", "pa_output", "waveform_1", "waveform_2"};
            loaded = load(file_path, values{:});

        case "lna_lte_data_5_20"
            data.f_1 = 5e6;
            data.f_2 = 5e6;
            data.fs = 245.76e6;
            data.f_1_offset = 5e6;
            data.f_2_offset = 20e6;
            data.f_pass = 7.5e6;
            data.f_stop = 9e6;
            data.stopband_attenuation = 80;
            data.use_shift_and_filter = true;

            values = {"options", "pa_output", "waveform_1", "waveform_2"};
            loaded = load(file_path, values{:});

        case "lna_lte_data_10_80_2level_m8"
            data.f_1 = 5e6;
            data.f_2 = 5e6;
            data.fs = 184.32e6;
            data.f_1_offset = 10e6;
            data.f_2_offset = 80e6;
            data.f_pass = 7.5e6;
            data.f_stop = 9e6;
            data.stopband_attenuation = 80;
            data.use_shift_and_filter = true;

            values = {"options", "pa_output", "waveform_1", "waveform_2"};
            loaded = load(file_path, values{:});

            loaded.pa_output = resample(loaded.pa_output, 1, 2);

        case "lna_lte_data_12_77_2level_m8"
            data.f_1 = 10e6;
            data.f_2 = 10e6;
            data.fs = 184.32e6;
            data.f_1_offset = 12.5e6;
            data.f_2_offset = 77.5e6;
            data.f_pass = 15e6;
            data.f_stop = 18e6;
            data.stopband_attenuation = 80;
            data.use_shift_and_filter = true;

            values = {"options", "pa_output", "waveform_1", "waveform_2"};
            loaded = load(file_path, values{:});

            loaded.pa_output = resample(loaded.pa_output, 1, 2);

        case "lna_lte_data_17_72_2level_m8"
            data.f_1 = 20e6;
            data.f_2 = 20e6;
            data.fs = 184.32e6;
            data.f_1_offset = 17.5e6;
            data.f_2_offset = 72.5e6;
            data.f_pass = 25e6;
            data.f_stop = 30e6;
            data.stopband_attenuation = 80;
            data.use_shift_and_filter = true;

            values = {"options", "pa_output", "waveform_1", "waveform_2"};
            loaded = load(file_path, values{:});

            loaded.pa_output = resample(loaded.pa_output, 1, 2);

        case "lna_huawei_data_40_110_5bw"
            data.f_1 = 5e6;
            data.f_2 = 5e6;
            data.fs = 245.76e6;
            data.f_1_offset = 40e6;
            data.f_2_offset = 110e6;
            data.f_pass = 7.5e6;
            data.f_stop = 9e6;
            data.stopband_attenuation = 30;
            data.use_shift_and_filter = true;

            values = {"pa_output", "waveform_1", "waveform_2"};
            loaded = load(file_path, values{:});

            loaded.pa_output = loaded.pa_output(:);
            loaded.waveform_1 = loaded.waveform_1(:);
            loaded.waveform_2 = loaded.waveform_2(:);

            min_length = min([ ...
                length(loaded.pa_output), ...
                length(loaded.waveform_1), ...
                length(loaded.waveform_2)]);

            loaded.waveform_1 = loaded.waveform_1(1:min_length);
            loaded.waveform_2 = loaded.waveform_2(1:min_length);

        case {"Info_RX_1", "Info_RX_2", "Info_RX_3", ...
              "Info_RX_4", "Info_RX_5", "Info_RX_6"}

            loaded = load(file_path, "RX");

            RX = loaded.RX;
            data.RX = RX;

            data.f_1 = RX.bw * 1e6;
            data.f_2 = RX.bw * 1e6;
            data.fs = 245.76e6;

            switch RX.bw
                case 5
                    data.f_1_offset = 40e6;
                    data.f_2_offset = 110e6;
                    data.f_pass = 7.5e6;
                    data.f_stop = 9e6;

                case 10
                    data.f_1_offset = 42.5e6;
                    data.f_2_offset = 107.5e6;
                    data.f_pass = 15e6;
                    data.f_stop = 18e6;

                case 20
                    data.f_1_offset = 47.5e6;
                    data.f_2_offset = 102.5e6;
                    data.f_pass = 25e6;
                    data.f_stop = 30e6;

                otherwise
                    error("Unsupported RX bandwidth: %g MHz", RX.bw);
            end

            data.stopband_attenuation = 80;
            data.use_shift_and_filter = false;

            loaded.pa_output = RX.y(:);
            loaded.waveform_1 = RX.x1(:);
            loaded.waveform_2 = RX.x2(:);
            loaded.noise = RX.noise(:);

        otherwise
            error("Unknown filename: %s", filename);
    end

    % Перенос загруженных переменных в выходную структуру
    names = fieldnames(loaded);

    for k = 1:numel(names)
        data.(names{k}) = loaded.(names{k});
    end

end
