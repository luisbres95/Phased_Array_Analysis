clc; clear; close all;

% --- Load the CSV into a numeric matrix ---
T = readtable('result_navigator.csv');
scanMatrix = [T{:,1}, T{:,2}, T{:,3}];
scanMatrix = scanMatrix(~any(isnan(scanMatrix),2),:); % remove empty row



%%

% --- Define tolerance for comparisons ---
tol = 1e-6;

% --- Grouping runs ---
xRuns = scanMatrix(abs(scanMatrix(:,3)) < tol, :); % fy ≈ 0
yRuns = scanMatrix(abs(scanMatrix(:,2)) < tol & scanMatrix(:,1) ~= 1, :); % fx ≈ 0
diagRuns = scanMatrix(abs(scanMatrix(:,2) - abs(scanMatrix(:,3))) < tol, :); % fx ≈ |fy|

% --- Reference frequency axis ---
fname_ref = sprintf('patch-Xband_nonPanel_%d.s1p', scanMatrix(1,1));
Sobj_ref = sparameters(fname_ref);
freq_ref = Sobj_ref.Frequencies/1e9; % GHz

% --- Function to compute return loss ---
getRL = @(fname) 20*log10(abs(squeeze(sparameters(fname).Parameters(1,1,:))));

%% --- Plot X-axis scans ---
figure; hold on; grid on;
for k = 1:size(xRuns,1)
    runID = xRuns(k,1);
    fname = sprintf('patch-Xband_nonPanel_%d.s1p', runID);

    Sobj = sparameters(fname);
    freq = Sobj.Frequencies/1e9; % GHz
    S11 = squeeze(Sobj.Parameters(1,1,:));
    RL = 20*log10(abs(S11));

    plot(freq, RL, 'LineWidth',1.3, 'DisplayName', ...
        sprintf('Run %d (fx=%.2f, fy=%.2f)', runID, xRuns(k,2), xRuns(k,3)));
end
xlabel('Frequency (GHz)'); ylabel('Return Loss (dB)');
title('Feedpoint Sweep - X-axis Scans');
legend show;

%% --- Plot Y-axis scans ---
figure; hold on; grid on;
for k = 1:size(yRuns,1)
    runID = yRuns(k,1);
    fname = sprintf('patch-Xband_nonPanel_%d.s1p', runID);

    Sobj = sparameters(fname);
    freq = Sobj.Frequencies/1e9;
    S11 = squeeze(Sobj.Parameters(1,1,:));
    RL = 20*log10(abs(S11));

    plot(freq, RL, 'LineWidth',1.3, 'DisplayName', ...
        sprintf('Run %d (fx=%.2f, fy=%.2f)', runID, yRuns(k,2), yRuns(k,3)));
end
xlabel('Frequency (GHz)'); ylabel('Return Loss (dB)');
title('Feedpoint Sweep - Y-axis Scans');
legend show;
%%
% Assume scanMatrix = [RunID, fx, fy]
% Sort by fy then fx to make grid consistent
sortedMatrix = sortrows(scanMatrix, [3, 2]); % sort by fy, then fx

% Reshape fx and fy into 10x10
fx_grid = reshape(sortedMatrix(:,2), 10, 10); % each row: constant fy
fy_grid = reshape(sortedMatrix(:,3), 10, 10); 
runID_grid = reshape(sortedMatrix(:,1), 10, 10);

diagRunIDs = diag(runID_grid);  % RunIDs along the diagonal
% disp('RunIDs on diagonal:');
disp(diagRunIDs);

% Optional: diagonal fx/fy
diagFX = diag(fx_grid);
diagFY = diag(fy_grid);

figure; hold on; grid on;

for k = 1:length(diagRunIDs)
    runID = diagRunIDs(k);
    fname = sprintf('patch-Xband_nonPanel_%d.s1p', runID);
    
    Sobj = sparameters(fname);
    freq = Sobj.Frequencies/1e9;  % GHz
    S11 = squeeze(Sobj.Parameters(1,1,:));
    RL = 20*log10(abs(S11));
    
    plot(freq, RL, 'LineWidth', 1.3, 'DisplayName', ...
        sprintf('Run %d (fx=%.2f, fy=%.2f)', runID, diagFX(k), diagFY(k)));
end

xlabel('Frequency (GHz)');
ylabel('Return Loss (dB)');
title('Feedpoint Sweep - Diagonal Scan Points');
legend show;

