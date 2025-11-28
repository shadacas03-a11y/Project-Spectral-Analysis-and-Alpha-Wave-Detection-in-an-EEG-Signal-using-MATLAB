%% Step 1 — Generation of a Simulated EEG Signal

fs = 250;                 % Sampling frequency (Hz)
t = 0:1/fs:20;            % Time vector (20 seconds)
N = length(t);            % Number of samples

% --- Background EEG noise (Gaussian noise) ---
eeg = 0.8 * randn(1, N);  % Random noise mimicking spontaneous EEG activity

% --- Alpha wave parameters ---
alpha_freq = 10;          % Alpha frequency (10 Hz)
alpha_wave = sin(2*pi*alpha_freq*t);

% --- Time intervals where alpha waves will appear ---
alpha_periods = [2 3; 6 7; 9 10; 13 14; 18 19];

% --- Insert alpha waves into the noisy EEG signal ---
for i = 1:size(alpha_periods, 1)
    idx = (t >= alpha_periods(i,1)) & (t <= alpha_periods(i,2));
    eeg(idx) = eeg(idx) + alpha_wave(idx);
end

% --- Plot simulated EEG signal ---
figure;
plot(t, eeg, 'b')
xlabel('Time (s)')
ylabel('Amplitude (µV)')
title('Simulated EEG Signal')
grid on

%% Step 2 — Spectral Analysis using FFT

% Compute FFT
Y = fft(eeg);                   
L = length(eeg);                

% Frequency axis
f = (0:L-1)*(fs/L);             

% Compute power spectrum
P2 = abs(Y/L).^2;               % Two-sided power
P1 = P2(1:floor(L/2));          % One-sided spectrum
f1 = f(1:floor(L/2));           % One-sided frequencies

% Plot power spectrum
figure;
plot(f1, P1, 'LineWidth', 1.2)
xlabel('Frequency (Hz)')
ylabel('Power')
title('Power Spectrum of the Simulated EEG Signal')
grid on
xlim([0 40])                    % Focus on EEG-relevant range


%% STEP 3 — Band-pass Filtering (8–12 Hz)

% Butterworth band-pass filter (4th order)
[b, a] = butter(4, [8 12] / (fs/2), 'bandpass');

% Apply the filter to isolate the alpha band
eeg_alpha = filtfilt(b, a, eeg);

% Plot filtered signal
figure;
plot(t, eeg_alpha, 'LineWidth', 1.2)
xlabel('Time (s)')
ylabel('Amplitude (µV)')
title('Band-pass Filtered EEG (8–12 Hz Alpha Band)')
grid on

%% STEP 4 — Alpha Wave Detection
%% Step 4 — Alpha Activity Detection
energy = eeg_alpha.^2;           % Compute the energy (squared signal)
mean_energy = mean(energy);      % Mean energy
std_energy = std(energy);        % Standard deviation

% Adaptive threshold
threshold = mean_energy + 1.5 * std_energy;

% Detect alpha activity
alpha_detected = energy > threshold;

% Plot EEG with detected alpha waves
figure;
plot(t, eeg);
hold on;
plot(t(alpha_detected), eeg(alpha_detected), 'ro');  % Highlight detected alpha
xlabel('Time (s)');
ylabel('Amplitude (µV)');
title('Simulated EEG with Detected Alpha Waves');
legend('EEG Signal', 'Detected Alpha Waves');
grid on

%% Step 5 — Final Visualization
figure;
subplot(2,1,1);
plot(t, eeg);
xlabel('Time (s)');
ylabel('Amplitude (µV)');
title('Original Simulated EEG Signal');

subplot(2,1,2);
plot(t, real(eeg_alpha));  % Use eeg_alpha instead of eeg_filtered
xlabel('Time (s)');
ylabel('Amplitude (µV)');
title('Filtered EEG Signal (Alpha Band 8–12 Hz)');
grid on

%% Step 6 — Adding EMG Noise
% Generate EMG noise (simplified as random high-frequency Gaussian)
emg_noise = 0.5 * randn(1, N);

% Add EMG noise to the EEG
eeg_with_emg = eeg + emg_noise;

% Band-pass filter the noisy EEG to isolate alpha band
eeg_with_emg_alpha = filtfilt(b, a, eeg_with_emg);

% Plot EEG with EMG noise and filtered version
figure;
subplot(2,1,1);
plot(t, eeg_with_emg);
xlabel('Time (s)');
ylabel('Amplitude (µV)');
title('EEG Signal with EMG Noise');
grid on

subplot(2,1,2);
plot(t, real(eeg_with_emg_alpha));
xlabel('Time (s)');
ylabel('Amplitude (µV)');
title('Filtered EEG Signal (Alpha Band with EMG Noise)');
grid on
