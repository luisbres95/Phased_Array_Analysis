clc; clear; close all;

%% === SETTINGS ===
configs = {'panel_half_lb','panel_2lb','sparse_half_lb','sparse_2lb'};
maxN = 8;   % arrays from 1x1 to 8x8

% storage for summary plots
fmins_all = struct();
RLavg_all = struct();
freqs_all = struct();

%% === Plot S11 only once (1x1 antenna) ===
fname = 'patch-Xband_S11.s1p';
Sobj_S11 = sparameters(fname);
S = Sobj_S11.Parameters;
freq_ref = Sobj_S11.Frequencies;   % reference frequency vector for interpolation
S11 = squeeze(S(1,1,:));
RL_1 = 20*log10(abs(S11));

figure;
plot(freq_ref/1e9, RL_1, 'b','LineWidth',1.5)
xlabel('Frequency (GHz)')
ylabel('Return Loss (dB)')
title('1x1 Antenna Return Loss (common to all configs)')
grid on

% Find min frequency for 1x1
[~, idx] = min(RL_1);
fmin_1 = freq_ref(idx);

%% === Loop over configurations (arrays 2x2 to 8x8) ===
for c = 1:numel(configs)
    cfg = configs{c};
    fmins = zeros(maxN,1);
    RLavg = cell(maxN,1);
    freqs = cell(maxN,1);

    % store 1x1 minimum
    fmins(1) = fmin_1;
    RLavg{1} = RL_1;
    freqs{1} = freq_ref;

    for n = 2:maxN
        nports = n^2;

        % filename convention
        fname = sprintf('patch-Xband_%dx%d%s.s%dp', n, n, cfg, nports);

        % load S-parameters
        Sobj = sparameters(fname);
        S = Sobj.Parameters;
        freq_array = Sobj.Frequencies;
        Nports = Sobj.NumPorts;

        %% === Individual reflection coefficient plots ===
        figure;
        hold on;
        for k = 1:Nports
            Sii = squeeze(S(k,k,:));
            Sii = Sii(:);
            % interpolate to reference freq
            Sii_interp = interp1(linspace(freq_array(1), freq_array(end), length(Sii)), Sii, freq_ref);
            RL = 20*log10(abs(Sii_interp));
            plot(freq_ref/1e9, RL, 'LineWidth', 1.2, ...
                'DisplayName',['S_{',num2str(k),',',num2str(k),'}']);
        end
        xlabel('Frequency (GHz)');
        ylabel('Return Loss (dB)');
        title(sprintf('%dx%d Array Reflections (%s)', n,n,strrep(cfg,'_',' ')));
        legend show; grid on;

        %% === Minimum return loss frequency ===
        minFreqs = zeros(Nports,1);
        for k = 1:Nports
            Sii = squeeze(S(k,k,:));
            Sii = Sii(:);
            Sii_interp = interp1(linspace(freq_array(1), freq_array(end), length(Sii)), Sii, freq_ref);
            RL = 20*log10(abs(Sii_interp));
            [~, idx] = min(RL);
            minFreqs(k) = freq_ref(idx);
        end
        fmins(n) = mean(minFreqs);

        %% === Average reflection coefficient (dB) ===
        RL_lin = zeros(length(freq_ref),1);
        for k = 1:Nports
            Sii = squeeze(S(k,k,:));
            Sii = Sii(:);
            Sii_interp = interp1(linspace(freq_array(1), freq_array(end), length(Sii)), Sii, freq_ref);
            RL_lin = RL_lin + abs(Sii_interp);
        end
        RLavg{n} = 20*log10(RL_lin/Nports);
        freqs{n} = freq_ref;
    end

    %% store results
    fmins_all.(cfg) = fmins;
    RLavg_all.(cfg) = RLavg;
    freqs_all.(cfg) = freqs;
end

%% === Combined Summary Plot 1: Min frequency trend across configs ===
figure; hold on;
arrayLabels = arrayfun(@(x) sprintf('%dx%d',x,x),1:maxN,'UniformOutput',false);
colors = lines(numel(configs));

% Define custom legend labels
legendLabels = {'Panel 0.5\lambda','Panel 2\lambda','Non-panel 0.5\lambda','Non-panel 2\lambda'};

for c = 1:numel(configs)
    cfg = configs{c};
    plot(1:maxN, fmins_all.(cfg)/1e9, '-o', ...
        'LineWidth',2, 'Color',colors(c,:), ...
        'DisplayName', legendLabels{c});
end

set(gca,'XTick',1:maxN,'XTickLabel',arrayLabels);
xlabel('Array Size');
ylabel('<f_{min}> (GHz)');
title('Average Resonance Across Configurations');
legend('show','Location','best');
grid on;


%% === Summary Plot 2: Average reflection curves per configuration ===
% Custom legend labels for configurations
configLabels = {'Panel 0.5\lambda','Panel 2\lambda','Non-panel 0.5\lambda','Non-panel 2\lambda'};

for c = 1:numel(configs)
    cfg = configs{c};
    figure; hold on;
    colors_array = lines(maxN);  % unique color per array size

    for n = 1:maxN
        freqs_plot = freqs_all.(cfg){n};
        RLavg_plot = RLavg_all.(cfg){n};
        plot(freqs_plot/1e9, RLavg_plot, 'LineWidth',1.5, 'Color',colors_array(n,:), ...
            'DisplayName', sprintf('%dx%d', n, n));
    end

    xlabel('Frequency (GHz)');
    ylabel('Average Reception (dB)');
    title(sprintf('Average Reception Spectra (%s)', configLabels{c}));
    legend('show','Location','best'); grid on;
end

%% === Store raw per-port reflection curves as well ===
RLraw_all = struct();

for c = 1:numel(configs)
    cfg = configs{c};
    RLraw = cell(maxN,1);
    freqs = cell(maxN,1);

    % 1x1 case
    RLraw{1} = {RL_1};   % store as cell of one port
    freqs{1} = freq_ref;

    for n = 2:maxN
        nports = n^2;
        fname = sprintf('patch-Xband_%dx%d%s.s%dp', n, n, cfg, nports);
        Sobj = sparameters(fname);
        S = Sobj.Parameters;
        freq_array = Sobj.Frequencies;

        % Collect per-port curves
        portCurves = cell(nports,1);
        for k = 1:nports
            Sii = squeeze(S(k,k,:));
            Sii = Sii(:);
            % Interpolate onto reference freq grid
            Sii_interp = interp1(linspace(freq_array(1), freq_array(end), length(Sii)), Sii, freq_ref);
            portCurves{k} = 20*log10(abs(Sii_interp));
        end
        RLraw{n} = portCurves;
        freqs{n} = freq_ref;
    end

    RLraw_all.(cfg) = RLraw;
end

%% === Scatter Plot: All minima across all ports with 4-column legend ===
figure; hold on;
colors = lines(numel(configs));
markers = {'o','s','^','d','v','>','<','*'};  % marker per array size (up to 7x7)
configLabels = {'Panel 0.5\lambda','Panel 2\lambda','Non-panel 0.5\lambda','Non-panel 2\lambda'};

legendHandles = gobjects(numel(configs)*maxN,1); % one entry per config per array
legendStrings = cell(numel(configs)*maxN,1);
idxLegend = 1;

for c = 1:numel(configs)
    cfg = configs{c};
    RLraw_cfg = RLraw_all.(cfg);
    freqs_cfg = freqs_all.(cfg);

    % loop arrays
    for n = 1:maxN
        portCurves = RLraw_cfg{n};
        fvec = freqs_cfg{n}/1e9;  % GHz

        for k = 1:numel(portCurves)
            RL = portCurves{k};
            % Find minima
            [~, locs] = findpeaks(-RL); 
            fmins_local = fvec(locs);
            RLmins_local = RL(locs);

            % Plot with marker/color rules
            if n == 1
                h = scatter(fmins_local, RLmins_local, 60, ...
                    'Marker', markers{n}, ...
                    'MarkerEdgeColor', colors(c,:), ...
                    'MarkerFaceColor', 'none'); % hollow circle
            else
                h = scatter(fmins_local, RLmins_local, 60, ...
                    'Marker', markers{n}, ...
                    'MarkerEdgeColor', 'k', ...
                    'MarkerFaceColor', colors(c,:));
            end

            % Only store one handle per config-array combination for legend
            if k == 1
                legendHandles(idxLegend) = h;
                legendStrings{idxLegend} = sprintf('%s %dx%d', configLabels{c}, n, n);
                idxLegend = idxLegend + 1;
            end
        end
    end
end

xlabel('Frequency (GHz)');
ylabel('Return Loss (dB)');
title('All Reflection Coefficient Minima Across Ports');
grid on;

% 4-column legend
lg = legend(legendHandles, legendStrings, 'Location','southeast');
lg.NumColumns = 4;

