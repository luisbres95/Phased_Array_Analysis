clc; clear; close all;

%% === Plot Return Loss and Transmission vs Frequency with Distance info ===

files = {'patch-Xband_nonPanel_1.s2p', ...
         'patch-Xband_nonPanel_2.s2p', ...
         'patch-Xband_nonPanel_3.s2p',...
         'patch-Xband_nonPanel_4.s2p',...
         'patch-Xband_nonPanel_5.s2p',...
         'patch-Xband_nonPanel_6.s2p'};

colors = {'b','r','g','k','m','c'};  % colors for each file

% Distances from 0.5 lambda to 2 lambda, 3 equally spaced points
distances = linspace(0.5, 0.55, length(files));  % [0.5 1.25 2]

figure;
hold on;

for k = 1:length(files)
    % Load S-parameter file
    Sobj = sparameters(files{k});
    S = Sobj.Parameters;
    freq = Sobj.Frequencies;   % frequency vector
    
    % Extract S-parameters
    S11 = squeeze(S(1,1,:));   % Return Loss
    S12 = squeeze(S(1,2,:));   % Transmission
    
    % Convert to dB
    RL = 20*log10(abs(S11));
    T  = 20*log10(abs(S12));
    
    % Plot Return Loss (solid)
    plot(freq/1e9, RL, 'Color', colors{k}, 'LineWidth', 1.5, ...
        'DisplayName', ['d = ' num2str(distances(k)) ' \lambda, RL']);
    
    % Plot Transmission (dashed, same color)
    plot(freq/1e9, T, '--', 'Color', colors{k}, 'LineWidth', 1.5, ...
        'DisplayName', ['d = ' num2str(distances(k)) ' \lambda, T']);
end

xlabel('Frequency (GHz)')
ylabel('Magnitude (dB)')
ylim([-50 0])
title('Return Loss (solid) and Transmission (dashed) | X-axis spacing')
grid on
legend('show','Location','southwest','NumColumns',2)
hold off
