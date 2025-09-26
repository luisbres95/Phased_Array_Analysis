% % Time-domain plot of two sinusoidal signals with a phase offset
% 
% % Parameters
% Fs = 1000; % Sampling frequency
% t = 0:1/Fs:1; % Time vector
% 
% % Frequency of the sinusoids
% f1 = 5; % Frequency of the first sinusoid
% f2 = 5; % Frequency of the second sinusoid
% phi = pi/2; % Phase offset
% 
% % Generate signals
% x1 = sin(2*pi*f1*t);
% x2 = sin(2*pi*f2*t + phi);
% 
% % Plotting
% figure(1);
% subplot(3,1,1)
% plot(t, x1, 'b', t, x2, 'r');
% xlabel('Time (s)');
% ylabel('Amplitude');
% legend('Signal 1', 'Signal 2');
% title('Time-Domain Plot with Phase Offset');
% 
% 
% % Phase plot of two sinusoidal signals with a phase offset
% 
% % Plotting
% subplot(3,1,2)
% plot(x1, x2, 'b');
% xlabel('Signal 1');
% ylabel('Signal 2');
% title('Phase Plot');
% 
% % Cross-spectral analysis of two sinusoidal signals with a phase offset
% 
% % Parameters
% N = length(t); % Number of samples
% frequencies = linspace(0, Fs/2, N/2 + 1); % Frequency vector
% 
% % Compute cross-spectrum
% Sxy = cpsd(x1, x2, [], [], N, Fs);
% 
% % Plotting
% subplot(3,1,3)
% plot(frequencies, angle(Sxy));
% xlabel('Frequency (Hz)');
% ylabel('Phase (radians)');
% title('Cross-Spectral Analysis');
% 
% 
% 
% Parameters
frequency = 1; % Frequency of the sinusoidal signals (in Hz)
time = 0:0.001:2; % Time vector
phase_offset1 = 0; % Phase offset for the first signal (in radians)
phase_offset2 = -pi/2; % Phase offset for the second signal (in radians)

% Generate sinusoidal signals
signal1 = sin(2*pi*frequency*time + phase_offset1);
signal2 = sin(2*pi*frequency*time + phase_offset2);

% Plot the signals
figure(1)
% subplot(2,1,1);
plot(time, signal1,'r','LineWidth',3);
hold on
title('Time Signals')
plot(time, signal2,'b','LineWidth',3);
plot(time,2*signal1,'g','LineWidth',3)
legend({'Signal 1','Signal 2','Beamformed Signal'})
xlabel('Time (s)');
ylabel('Amplitude');
title('Beamforming of Signals Example')
grid
hold off

% % Calculate and plot the phase difference
% phase_difference = angle(signal2 .* conj(signal1));
% % Calculate the time offset
% time_offset = phase_difference / (2*pi*frequency);
% 
% subplot(2,1,2);
% plot(time, phase_difference);
% 
% xlabel('Time (s)');
% ylabel('Phase Difference (rad)');
% 
% % Calculate the average phase difference
% average_phase_difference = mean(rad2deg(phase_difference));
% title("Phase Difference, Average: "+num2str(average_phase_difference));
% % disp(['Average Phase Difference: ', num2str(average_phase_difference)]);


% figure(2)
% % Plot the signals and phase difference
% % Display the average time offset
% average_time_offset = mean(time_offset);
% % disp(['Average Time Offset: ', num2str(average_time_offset)]);
% subplot(3,1,1);
% plot(time, signal1);
% title('Signal 1');
% subplot(3,1,2);
% plot(time, signal2);
% title('Signal 2');
% subplot(3,1,3);
% plot(time, phase_difference);
% hold on;
% plot(time, time_offset, 'r--', 'LineWidth', 2);
% title("Phase Difference and Time Offset: "+num2str(average_time_offset));
% xlabel('Time (s)');
% ylabel('Phase Difference (rad) / Time Offset (s)');
% legend('Phase Difference', 'Time Offset');


