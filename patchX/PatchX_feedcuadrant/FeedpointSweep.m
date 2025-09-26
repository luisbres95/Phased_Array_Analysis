clc; clear; close all;



% Define file names and coordinates
files = {
    'patch-Xband_nonPanel_1.s1p',  3.22,  3.17;
    'patch-Xband_nonPanel_2.s1p', -3.22,  3.17;
    'patch-Xband_nonPanel_3.s1p', -3.22, -3.17;
    'patch-Xband_nonPanel_4.s1p',  3.22, -3.17;
};

% Plot
figure; hold on; grid on;

for k = 1:size(files,1)
    fname = files{k,1};
    fx = files{k,2};
    fy = files{k,3};
    
    % Load s-parameters
    Sobj = sparameters(fname);
    freq = Sobj.Frequencies/1e9; % GHz
    S11 = squeeze(Sobj.Parameters(1,1,:));
    RL = 20*log10(abs(S11));
    
    % Plot each curve
    plot(freq, RL, 'LineWidth', 1.5, 'DisplayName', ...
        sprintf('fx=%.2f mm, fy=%.2f mm', fx, fy));
end

xlabel('Frequency (GHz)');
ylabel('Return Loss (dB)');
title('Return Loss for 4-Quadrant Positions');
legend show;
