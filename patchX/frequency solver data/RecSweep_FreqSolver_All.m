clc; clear; close all;

% === SETTINGS ===
% configs = {'panel_half_lb','panel_053lb','panel_054lb','panel_055lb','panel_056lb', ...
%             'panel_06lb','panel_2lb',...
%            'sparse_half_lb','sparse_053lb','sparse_054lb','sparse_055lb','sparse_056lb',...
%            'sparse_06lb','sparse_2lb'};
configs = {'panel_06lb','panel_2lb',...
           'sparse_06lb','sparse_2lb'};
maxN = 8;   % arrays from 1x1 to 7x7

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

% figure;
% plot(freq_ref/1e9, RL_1, 'b','LineWidth',1.5)
% xlabel('Frequency (GHz)')
% ylabel('Return Loss (dB)')
% title('1x1 Antenna Return Loss (common to all configs)')
% grid on

% Find min frequency for 1x1
[~, idx] = min(RL_1);
fmin_1 = freq_ref(idx);

%% === Loop over configurations (arrays 2x2 to 7x7) ===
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

        % === Individual reflection coefficient plots ===
        % figure;
        % hold on;
        for k = 1:Nports
            Sii = squeeze(S(k,k,:));
            Sii = Sii(:);
            % interpolate to reference freq
            Sii_interp = interp1(linspace(freq_array(1), freq_array(end), length(Sii)), Sii, freq_ref);
            RL = 20*log10(abs(Sii_interp));
            % plot(freq_ref/1e9, RL, 'LineWidth', 1.2, ...
            %     'DisplayName',['S_{',num2str(k),',',num2str(k),'}']);
        end
        % xlabel('Frequency (GHz)');
        % ylabel('Return Loss (dB)');
        % title(sprintf('%dx%d Array Reflections (%s)', n,n,strrep(cfg,'_',' ')));
        % legend show; grid on;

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

% --- Generate legend labels automatically from configs ---
% legendLabels = {'Panel 0.5\lambda','Panel 0.53\lambda','Panel 0.54\lambda','Panel 0.55\lambda','Panel 0.56\lambda', ...
%     'Panel 0.6\lambda','Panel 2\lambda',...
%     'Non-panel 0.5\lambda','Non-panel 0.53\lambda','Non-panel 0.54\lambda','Non-panel 0.55\lambda','Non-panel 0.56\lambda',...
%     'Non-panel 0.6\lambda','Non-panel 2\lambda'};
legendLabels = {...
    'Panel 0.6\lambda','Panel 2\lambda',...
    'Non-panel 0.6\lambda','Non-panel 2\lambda'};


% --- Assign colors dynamically based on unique spacing values ---
% Extract all spacing tokens from configs
spacings = cell(size(configs));
for c = 1:numel(configs)
    spacing = extractAfter(configs{c},'_');
    spacing = strrep(spacing,'lb','');
    spacings{c} = spacing;
end
uniqueSpacings = unique(spacings,'stable');

% Generate colormap automatically (one color per unique spacing)
cmap = lines(numel(uniqueSpacings));   % can swap with other MATLAB colormaps
colorMap = containers.Map(uniqueSpacings, num2cell(cmap,2));

% --- Line styles: panel vs non-panel ---
style_panel    = '-';   % solid line for panel
style_nonpanel = '--';  % dashed line for non-panel

% --- Plot ---
for c = 1:numel(configs)
    cfg = configs{c};

    % Extract spacing key
    spacing = extractAfter(cfg,'_');
    spacing = strrep(spacing,'lb','');

    % Select color
    colorSel = colorMap(spacing);

    % Select style
    if contains(cfg,'panel')
        styleSel = style_panel;
    elseif contains(cfg,'sparse')
        styleSel = style_nonpanel;
    end

    plot(1:maxN, fmins_all.(cfg)/1e9, ...
        'LineStyle',styleSel, ...
        'LineWidth',2, 'Color',colorSel, ...
        'DisplayName', legendLabels{c});
end

set(gca,'XTick',1:maxN,'XTickLabel',arrayLabels);
xlabel('Array Size');
ylabel('<f_{min}> (GHz)');
ylim([8 8.5])
title('Average Resonance Across Configurations');
legend('show','Location','best','NumColumns',2);
grid on;




%% === Summary Plot 2: Average reflection curves per configuration ===
% % Custom legend labels for configurations
% configLabels = legendLabels;  % reuse
% 
% for c = 1:numel(configs)
%     cfg = configs{c};
%     figure; hold on;
%     colors_array = lines(maxN);  % unique color per array size
% 
%     for n = 1:maxN
%         freqs_plot = freqs_all.(cfg){n};
%         RLavg_plot = RLavg_all.(cfg){n};
%         plot(freqs_plot/1e9, RLavg_plot, 'LineWidth',1.5, 'Color',colors_array(n,:), ...
%             'DisplayName', sprintf('%dx%d', n, n));
%     end
% 
%     xlabel('Frequency (GHz)');
%     ylabel('Average Reception (dB)');
%     title(sprintf('Average Reception Spectra (%s)', configLabels{c}));
%     legend('show','Location','best'); grid on;
% end
% %% === Summary Plot 3 (Resonance of averaged RL per config) ===
% figure; hold on;
% arrayLabels = arrayfun(@(x) sprintf('%dx%d',x,x),1:maxN,'UniformOutput',false);
% 
% % --- Extract all spacing tokens from configs ---
% spacings = cell(size(configs));
% for c = 1:numel(configs)
%     spacing = extractAfter(configs{c},'_');
%     spacing = strrep(spacing,'lb','');
%     spacings{c} = spacing;
% end
% uniqueSpacings = unique(spacings,'stable');
% 
% % --- Generate colormap automatically (consistent with Plot 1) ---
% cmap = lines(numel(uniqueSpacings));
% colorMap = containers.Map(uniqueSpacings, num2cell(cmap,2));
% 
% % --- Line styles ---
% style_panel    = '-';   % solid line for panel
% style_nonpanel = '--';  % dashed line for non-panel
% 
% % --- Compute resonance frequencies from averaged RL ---
% fmins_avgRL = struct();
% for c = 1:numel(configs)
%     cfg = configs{c};
%     fmins_cfg = zeros(maxN,1);
% 
%     for n = 1:maxN
%         freqs_plot = freqs_all.(cfg){n};
%         RLavg_plot = RLavg_all.(cfg){n};
% 
%         % resonance of averaged RL curve
%         [~, idxMin] = min(RLavg_plot);
%         fmins_cfg(n) = freqs_plot(idxMin);
%     end
%     fmins_avgRL.(cfg) = fmins_cfg;
% end
% 
% % --- Plot ---
% for c = 1:numel(configs)
%     cfg = configs{c};
% 
%     % Extract spacing key
%     spacing = extractAfter(cfg,'_');
%     spacing = strrep(spacing,'lb','');
% 
%     % Select color
%     colorSel = colorMap(spacing);
% 
%     % Select style
%     if contains(cfg,'panel')
%         styleSel = style_panel;
%         baseName = 'Panel';
%     elseif contains(cfg,'sparse')
%         styleSel = style_nonpanel;
%         baseName = 'Non-panel';
%     end
% 
%     % Legend label
%     if strcmp(spacing,'half')
%         spacingLabel = '0.5\lambda';
%     else
%         spacingLabel = ['0.', spacing, '\lambda'];
%     end
%     legendLabel = sprintf('%s %s', baseName, spacingLabel);
% 
%     % Plot resonance trend
%     plot(1:maxN, fmins_avgRL.(cfg)/1e9, ...
%         'LineStyle',styleSel, ...
%         'LineWidth',2, 'Color',colorSel, ...
%         'DisplayName', legendLabel);
% end
% 
% set(gca,'XTick',1:maxN,'XTickLabel',arrayLabels);
% xlabel('Array Size');
% ylabel('f_{res} of avg RL (GHz)');
% ylim([8 8.5])
% title('Resonance Trend (from Averaged Return Loss)');
% legend('show','Location','best','NumColumns',2);
% grid on;

%% === Bandwidth calculation (–10 dB threshold) ===
BW_ports_all = struct();
BW_avgRL_all = struct();
FBW_ports_all = struct();   % fractional BW
FBW_avgRL_all = struct();

for c = 1:numel(configs)
    cfg = configs{c};
    fmins = fmins_all.(cfg);      % from earlier resonance calc
    BW_ports = zeros(maxN,1);     
    BW_avgRL = zeros(maxN,1);
    FBW_ports = zeros(maxN,1);
    FBW_avgRL = zeros(maxN,1);

    for n = 1:maxN
        freqs_plot = freqs_all.(cfg){n};
        RLavg_plot = RLavg_all.(cfg){n};

        %% --- (A) Average bandwidth across ports ---
        nports = n^2;
        bw_vals = zeros(nports,1);
        for k = 1:nports
            Sii = squeeze(S(k,k,:));
            Sii = Sii(:);
            % interpolate each port RL to reference freqs
            Sii_interp = interp1(linspace(freqs_plot(1), freqs_plot(end), length(Sii)), Sii, freq_ref);
            RL = 20*log10(abs(Sii_interp));

            mask = RL <= -10;
            if any(mask)
                f_lo = freq_ref(find(mask,1,'first'));
                f_hi = freq_ref(find(mask,1,'last'));
                bw_vals(k) = (f_hi - f_lo);
            else
                bw_vals(k) = 0;
            end
        end
        BW_ports(n) = mean(bw_vals);

        %% --- (B) Bandwidth from averaged RL curve ---
        mask_avg = RLavg_plot <= -10;
        if any(mask_avg)
            f_lo = freqs_plot(find(mask_avg,1,'first'));
            f_hi = freqs_plot(find(mask_avg,1,'last'));
            BW_avgRL(n) = (f_hi - f_lo);
        else
            BW_avgRL(n) = 0;
        end

        %% --- (C) Fractional BW (%)
        if fmins(n) > 0
            FBW_ports(n) = (BW_ports(n) / fmins(n)) * 100;
            FBW_avgRL(n) = (BW_avgRL(n) / fmins(n)) * 100;
        end
    end

    BW_ports_all.(cfg) = BW_ports;
    BW_avgRL_all.(cfg) = BW_avgRL;
    FBW_ports_all.(cfg) = FBW_ports;
    FBW_avgRL_all.(cfg) = FBW_avgRL;
end

%% === Combined Plot: Absolute + Fractional Bandwidth ===
figure; hold on;
ylim([240 460])
arrayLabels = arrayfun(@(x) sprintf('%dx%d',x,x),1:maxN,'UniformOutput',false);

cmap = lines(numel(configs));  % consistent colormap

% --- Plot absolute BW on left axis ---
yyaxis left
for c = 1:numel(configs)
    cfg = configs{c};
    plot(1:maxN, BW_avgRL_all.(cfg)/1e6, '-', 'LineWidth',1.5, ...
        'Color', cmap(c,:), ...
        'DisplayName', legendLabels{c});
end
ylabel('Bandwidth (MHz)');
ax = gca;
ax.YColor = [0 0 0];   % left axis black

% --- Sync right axis to fractional BW (%)
yyaxis right
% Collect values to determine scaling
BWvals = []; FBWvals = [];
for c = 1:numel(configs)
    cfg = configs{c};
    BWvals = [BWvals; BW_avgRL_all.(cfg)(:)];     % Hz
    FBWvals = [FBWvals; FBW_avgRL_all.(cfg)(:)];  % %
end

% Conversion factor (global average ratio)
scale = mean(FBWvals ./ (BWvals/1e6), 'omitnan');

% Match limits and ticks
ax.YAxis(2).Limits = ax.YAxis(1).Limits * scale;
ax.YAxis(2).TickValues = ax.YAxis(1).TickValues * scale;
ax.YAxis(2).TickLabels = arrayfun(@(x) sprintf('%.2g',x), ax.YAxis(2).TickValues, 'UniformOutput', false);
ax.YAxis(2).Color = [0 0 0];   % right axis black
ylabel('Bw/f_{res} (%)');

% --- Shared formatting ---
set(gca,'XTick',1:maxN,'XTickLabel',arrayLabels);
xlabel('Array Size');

title('Bandwidth Comparison (-10 dB)');
legend('show','Location','best','NumColumns',2);
grid on;
