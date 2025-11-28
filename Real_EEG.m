clc; clear; close all;

% Real EEG / (PhysioNet) S001
% -----------------------------------------------------
% PART 1 — Load a real EEG signal and plot 10 seconds 
% -----------------------------------------------------

% 1. Set the path and filename of the EDF file
filepath = 'C:\Users\CAMILA CASTRO\Documents\Practical work , files-20251118\Real EEG';
filename = 'S001R01.edf';
fullpath = fullfile(filepath, filename);

% 2. Check if the file exists
if ~isfile(fullpath)
    error('The EDF file was not found: %s', fullpath);
end

% 3. Read the EDF file (MATLAB returns a timetable)
EEG = edfread(fullpath);

% 4. Display all available channels
disp('Available channels:')
disp(EEG.Properties.VariableNames)

% 5. Select one channel (here: the first channel, Fc5_)
channel_name = EEG.Properties.VariableNames{1};
disp(['Using channel: ', channel_name]);

raw_channel = EEG.(channel_name);

% -----------------------------------------------------
% 6. Convert the channel into a continuous numeric vector
%    Some EDF files return channels as cell arrays
% -----------------------------------------------------
if iscell(raw_channel)
    eeg_real = [];
    for i = 1:length(raw_channel)
        eeg_real = [eeg_real; raw_channel{i}(:)];
    end
elseif isnumeric(raw_channel)
    eeg_real = raw_channel;
else
    error('Unknown channel format.');
end

% 7. Sampling rate of PhysioNet EEG Motor Movement dataset
fs_real = 160;

% 8. Create a time vector with the correct number of samples
total_samples = length(eeg_real);
t_real = (0:total_samples-1) / fs_real;

% 9. Extract the first 10 seconds (1600 samples)
samples_10s = fs_real * 10;

if samples_10s > total_samples
    error('Not enough samples in the signal to extract 10 seconds.');
end

segment = eeg_real(1:samples_10s);
t_segment = t_real(1:samples_10s);

% 10. Plot the 10-second EEG segment
figure;
plot(t_segment, segment)
xlabel('Time (s)')
ylabel('Amplitude (µV)')

% Fix underscores in the channel name for the title
safe_channel = strrep(channel_name, '_', '\_');

title(['Real EEG - First 10 seconds - Channel: ', safe_channel], 'Interpreter', 'tex')
grid on;

% -----------------------------------------------------
% PART 2 — Spectral Analysis (FFT)
% -----------------------------------------------------

% Use the 10-second segment from Part 1
x = segment;         % EEG segment
N = length(x);       % number of samples
fs = fs_real;        % sampling frequency

% Compute FFT
X = fft(x);

% Compute the two-sided spectrum, then convert to single-sided
P2 = abs(X/N);                 % two-sided amplitude spectrum
P1 = P2(1:N/2+1);              % single-sided spectrum
P1(2:end-1) = 2*P1(2:end-1);   % account for energy in negative frequencies

% Frequency vector
f = fs*(0:(N/2))/N;

% Plot power spectrum
figure;
plot(f, P1);
xlabel('Frequency (Hz)');
ylabel('Amplitude (\muV)');
title(['EEG Power Spectrum (FFT) — Channel ', safe_channel], 'Interpreter','tex');
grid on;

% Highlight alpha band (8–12 Hz)
hold on;
alpha_idx = f >= 8 & f <= 12;
plot(f(alpha_idx), P1(alpha_idx), 'r', 'LineWidth', 2);
legend('EEG Spectrum', 'Alpha Band (8-12 Hz)');

% -----------------------------------------------------
% PART 3 — Band-pass Filtering (Alpha Band: 8–12 Hz)
% -----------------------------------------------------

% Design a 4th-order Butterworth band-pass filter
n = 4;                 % filter order
Wn = [8 12]/(fs_real/2); % normalized cutoff frequencies
[b, a] = butter(n, Wn, 'bandpass');

% Apply the filter using zero-phase filtering to avoid phase shift
alpha_signal = filtfilt(b, a, segment);

% Plot filtered alpha band signal
figure;
plot(t_segment, alpha_signal);
xlabel('Time (s)');
ylabel('Amplitude (\muV)');
title(['Filtered Alpha Band (8–12 Hz) — Channel ', safe_channel], 'Interpreter','tex');
grid on;

% -----------------------------------------------------
% PART 4 — Alpha Activity Detection
% -----------------------------------------------------

% Compute local energy of the alpha-filtered signal
energy = alpha_signal.^2;

% Define adaptive threshold: mean + 0.5*std
threshold = mean(energy) + 0.5*std(energy);

% Detect alpha activity segments
alpha_active = energy > threshold;

% Plot original EEG segment with detected alpha regions
figure;
plot(t_segment, segment, 'b', 'DisplayName','Original EEG'); hold on;
plot(t_segment(alpha_active), segment(alpha_active), 'r', 'LineWidth', 1.5, 'DisplayName','Detected Alpha');
xlabel('Time (s)');
ylabel('Amplitude (\muV)');
title(['Alpha Activity Detection — Channel ', safe_channel], 'Interpreter','tex');
legend show;
grid on;

% -----------------------------------------------------
% PART 5 — Final Visualization
% -----------------------------------------------------

figure;
% Plot original EEG
plot(t_segment, segment, 'b', 'DisplayName','Original EEG'); hold on;

% Highlight detected alpha segments
plot(t_segment(alpha_active), segment(alpha_active), 'r', 'LineWidth', 2, 'DisplayName','Detected Alpha');

xlabel('Time (s)');
ylabel('Amplitude (\muV)');
title(['EEG with Detected Alpha Regions — Channel ', safe_channel], 'Interpreter','tex');
legend show;
grid on;

% -----------------------------------------------------
% PART 6 — Adding EMG Noise
% -----------------------------------------------------

% 1. Generate simulated EMG noise (high-frequency)
rng(0); % for reproducibility
emg_amp = 20; % amplitude of EMG noise (µV)
emg_noise = emg_amp * randn(size(segment)); % Gaussian white noise

% Optionally, bandpass filter EMG in 20-80 Hz
% Band-pass filter EMG noise (20–79 Hz)
[b_emg, a_emg] = butter(4, [20 79]/(fs_real/2), 'bandpass');
emg_noise = filtfilt(b_emg, a_emg, emg_noise);

% 2. Add EMG noise to the original EEG
eeg_noisy = segment + emg_noise;

% 3. Band-pass filter alpha band (8–12 Hz) on noisy EEG
alpha_noisy = filtfilt(b, a, eeg_noisy);

% 4. Compute local energy and threshold for alpha detection
energy_noisy = alpha_noisy.^2;
threshold_noisy = mean(energy_noisy) + 0.5*std(energy_noisy);
alpha_active_noisy = energy_noisy > threshold_noisy;

% 5. Plot noisy EEG with detected alpha segments
figure;
plot(t_segment, eeg_noisy, 'b', 'DisplayName','Noisy EEG'); hold on;
plot(t_segment(alpha_active_noisy), eeg_noisy(alpha_active_noisy), 'r', 'LineWidth', 2, 'DisplayName','Detected Alpha');
xlabel('Time (s)');
ylabel('Amplitude (\muV)');
title(['EEG with EMG Noise — Alpha Detection (Channel ', safe_channel, ')'], 'Interpreter','tex');
legend show;
grid on;
