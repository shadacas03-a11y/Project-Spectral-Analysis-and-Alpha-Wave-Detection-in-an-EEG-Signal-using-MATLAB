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
