function MLS_data = MSL_extractor(Vbp, Az_Elec, El_Elec, Az, El, y)
% MSL_extractor
%   Extracts main lobe (ML), side lobe (SL), and beamwidth metrics
%   from a beam pattern array, with steering-angle awareness and robust
%   fallback for small arrays.
%
% Inputs:
%   Vbp     - Beam pattern array [dBi]
%   Az_Elec - Electronic azimuth steering angle [deg]
%   El_Elec - Electronic elevation steering angle [deg]
%   Az      - Azimuth vector [deg]
%   El      - Elevation vector [deg]
%   y       - Antenna y-coordinates (used to detect linear arrays)
%
% Outputs:
%   MLS_data.MainLobe - Main lobe levels [dBi]
%   MLS_data.SideLobe - Side lobe levels [dBi]
%   MLS_data.ind      - Indices of detected sidelobes
%   MLS_data.bw       - Approximate beamwidths [deg]
%   MLS_data.FWHM     - Full-width half-maximum [deg]
%   MLS_data.skyG     - Sky gain average [dBi]
%   MLS_data.MLrot    - Rotated main lobe slice [dBi]

%% Sky gain calculation (northern hemisphere, weighted)
northern_hemisphere_indices = find(El >= 0 & El <= 90);
Vuhf_northern = Vbp(northern_hemisphere_indices, :);
Vuhf_N_lin = 10.^(Vuhf_northern/10);
El_rad = deg2rad(El(northern_hemisphere_indices));

cos_weight = sin(El_rad); % weighting
weighted_Vbp = Vuhf_N_lin .* cos_weight(:);
average_Vbp = mean(weighted_Vbp(:));
skyG = 10*log10(pi * average_Vbp / 2);

%% Initialize arrays
El_ind = find(El == El_Elec);

SideLobe = zeros(1, length(Az));
ind = SideLobe;
bw = SideLobe;
MainLobe = SideLobe;
FWHM = SideLobe;
MLrot = SideLobe;

SideLobeUU = zeros(3, length(Az));
indUU = SideLobeUU;
bwUU = indUU;

%% Rotate pattern for FWHM calculation
ax1 = rotz(Az_Elec) * roty(-(90-El_Elec));
Vbp_rot = rotpat(Vbp, Az, El, ax1);
El_ind_rot = find(El == 90);

%% Handle linear vs general array
if all(y == 0)
    % ===== Linear array case =====
    for j = 1:length(Az)
        MainLobe(j) = Vbp(El_ind, j);

        % Detect sidelobes robustly
        if El_Elec == 90
            % Zenith pointing → pick strongest sidelobe
            [peaks, peakIdx] = findpeaks(Vbp(:, j), 'NPeaks', 1, 'SortStr', 'descend');
            pick = 1;
        elseif MainLobe(j) == max(Vbp(:, j)) || El_Elec < 90
            % Broadside or near-broadside steering → use 2nd peak if it exists
            [peaks, peakIdx] = findpeaks(Vbp(:, j), 'NPeaks', 3, 'SortStr', 'descend');
            pick = min(2, length(peaks));
        else
            % Off-broadside steering → only take strongest sidelobe
            [peaks, peakIdx] = findpeaks(Vbp(:, j), 'NPeaks', 1, 'SortStr', 'descend');
            pick = 1;
        end

        if isempty(peaks)
            % === Fallback ===
            if j > 1
                SideLobe(j) = SideLobe(j-1);
                ind(j) = ind(j-1);
                bw(j) = bw(j-1);
            else
                SideLobe(j) = MainLobe(j);
                ind(j) = El_ind;
                bw(j) = 0;
            end
        else
            SideLobe(j) = peaks(pick);
            ind(j) = peakIdx(pick);
            bw(j) = (90 - abs(El(ind(j)))) * 2;
        end

        % === FWHM ===
        if El_Elec >= 20
            ElrotBand = find(El >= 80 & El <= 90);
        elseif El_Elec < 20 && El_Elec > 10
            ElrotBand = find(El >= 60 & El <= 90);
        else
            ElrotBand = find(El >= 40 & El <= 90);
        end

        MLrot(j) = Vbp_rot(El_ind_rot, j);
        half_max = 10*log10((10.^(MLrot(j)/10)/2));
        above_half_max = find(Vbp_rot(ElrotBand,j) >= half_max)';
        below_half_max = find(Vbp_rot(ElrotBand,j) <= half_max)';

        if ~isempty(above_half_max) && ~isempty(below_half_max)
            el_above = ElrotBand(above_half_max(1));
            el_below = ElrotBand(below_half_max(end));
            diff = (El(el_above) + El(el_below)) / 2;
            FWHM(j) = (90 - diff) * 2;
        else
            FWHM(j) = NaN;
        end
    end
else
    % ===== General array case =====
    for j = 1:length(Az)
        MainLobe(j) = Vbp(El_ind, j);

        if El_Elec == 90
            [peaks, peakIdx] = findpeaks(Vbp(:, j), 'NPeaks', 1, 'SortStr', 'descend');
            pick = 1;
        elseif MainLobe(j) == max(Vbp(:, j)) || El_Elec < 90
            [peaks, peakIdx] = findpeaks(Vbp(:, j), 'NPeaks', 3, 'SortStr', 'descend');
            pick = min(2, length(peaks));
        else
            [peaks, peakIdx] = findpeaks(Vbp(:, j), 'NPeaks', 1, 'SortStr', 'descend');
            pick = 1;
        end

        if isempty(peaks)
            if j > 1
                SideLobe(j) = SideLobe(j-1);
                ind(j) = ind(j-1);
                bw(j) = bw(j-1);
            else
                SideLobe(j) = MainLobe(j);
                ind(j) = El_ind;
                bw(j) = 0;
            end
        else
            SideLobe(j) = peaks(pick);
            ind(j) = peakIdx(pick);
            bw(j) = (90 - abs(El(ind(j)))) * 2;
        end

        % === FWHM ===
        if El_Elec >= 20
            ElrotBand = find(El >= 80 & El <= 90);
        elseif El_Elec < 20 && El_Elec > 10
            ElrotBand = find(El >= 60 & El <= 90);
        else
            ElrotBand = find(El >= 40 & El <= 90);
        end

        MLrot(j) = Vbp_rot(El_ind_rot, j);
        half_max = 10*log10((10.^(MLrot(j)/10)/2));
        above_half_max = find(Vbp_rot(ElrotBand,j) >= half_max)';
        below_half_max = find(Vbp_rot(ElrotBand,j) <= half_max)';

        if ~isempty(above_half_max) && ~isempty(below_half_max)
            el_above = ElrotBand(above_half_max(1));
            el_below = ElrotBand(below_half_max(end));
            diff = (El(el_above) + El(el_below)) / 2;
            FWHM(j) = (90 - diff) * 2;
        else
            FWHM(j) = NaN;
        end
    end
end

%% Handle NaNs or zeros in FWHM: robust linear half-power + closest-value fallback
for j = 1:length(FWHM)
    if isnan(FWHM(j)) || FWHM(j) == 0
        if length(y) == 1
            cutPattern_dB = Vbp(:, j); 
        else
            cutPattern_dB = Vbp_rot(:, j); 
        end

        cutPattern_lin = 10.^(cutPattern_dB / 10);
        [ML_lin, MLidx] = max(cutPattern_lin);

        if ML_lin <= 0
            FWHM(j) = 0;
            continue;
        end

        half_lin = ML_lin / 2;

        left_segment = cutPattern_lin(1:MLidx);
        [~, leftRel] = min(abs(left_segment - half_lin));
        leftIdx = leftRel;

        right_segment = cutPattern_lin(MLidx:end);
        [~, rightRel] = min(abs(right_segment - half_lin));
        rightIdx = MLidx + rightRel - 1;

        leftIdx = max(1, min(length(El), leftIdx));
        rightIdx = max(1, min(length(El), rightIdx));

        FWHM_val = El(rightIdx) - El(leftIdx);

        if isempty(FWHM_val) || ~isfinite(FWHM_val) || FWHM_val < 0
            FWHM(j) = 0;
        else
            FWHM(j) = FWHM_val;
        end
    end
end

%% Pack outputs
MLS_data.MainLobe = MainLobe;
MLS_data.SideLobe = SideLobe;
MLS_data.ind = ind;
MLS_data.bw = bw;
MLS_data.FWHM = FWHM;
MLS_data.skyG = skyG;
MLS_data.MLrot = MLrot;

end

% function MLS_data = MSL_extractor(Vbp, Az_Elec, El_Elec, Az, El, y)
% % MSL_extractor
% %   Extracts main lobe (ML), side lobe (SL), and beamwidth metrics
% %   from a beam pattern array.
% %
% % Inputs:
% %   Vbp     - Beam pattern array [dBi]
% %   Az_Elec - Electronic azimuth steering angle [deg]
% %   El_Elec - Electronic elevation steering angle [deg]
% %   Az      - Azimuth vector [deg]
% %   El      - Elevation vector [deg]
% %   y       - Antenna y-coordinates (used to detect linear arrays)
% %
% % Outputs:
% %   MLS_data.MainLobe - Main lobe levels [dBi]
% %   MLS_data.SideLobe - Side lobe levels [dBi]
% %   MLS_data.ind      - Indices of detected sidelobes
% %   MLS_data.bw       - Approximate beamwidths [deg]
% %   MLS_data.FWHM     - Full-width half-maximum [deg]
% %   MLS_data.skyG     - Sky gain average [dBi]
% %   MLS_data.MLrot    - Rotated main lobe slice [dBi]
% 
% %% Sky gain calculation (northern hemisphere, weighted)
% northern_hemisphere_indices = find(El >= 0 & El <= 90);
% Vuhf_northern = Vbp(northern_hemisphere_indices, :);
% Vuhf_N_lin = 10.^(Vuhf_northern/10);
% El_rad = deg2rad(El(northern_hemisphere_indices));
% 
% cos_weight = sin(El_rad); % weighting
% weighted_Vbp = Vuhf_N_lin .* cos_weight(:);
% average_Vbp = mean(weighted_Vbp(:));
% skyG = 10*log10(pi * average_Vbp / 2);
% 
% %% Initialize arrays
% El_ind = find(El == El_Elec);
% 
% SideLobe = zeros(1, length(Az));
% ind = SideLobe;
% bw = SideLobe;
% MainLobe = SideLobe;
% FWHM = SideLobe;
% MLrot = SideLobe;
% 
% SideLobeUU = zeros(3, length(Az));
% indUU = SideLobeUU;
% bwUU = indUU;
% 
% %% Rotate pattern for FWHM calculation
% ax1 = rotz(Az_Elec) * roty(-(90-El_Elec));
% Vbp_rot = rotpat(Vbp, Az, El, ax1);
% El_ind_rot = find(El == 90);
% 
% %% Handle linear vs general array
% if all(y == 0)
%     % ===== Linear array case =====
%     for j = 1:length(Az)
%         MainLobe(j) = Vbp(El_ind, j);
% 
%         % Detect sidelobes robustly
%         [peaks, peakIdx] = findpeaks(Vbp(:, j), 'NPeaks', 3, 'SortStr', 'descend');
% 
%         if isempty(peaks)
%             % fallback: reuse previous
%             if j > 1
%                 SideLobe(j) = SideLobe(j-1);
%                 ind(j) = ind(j-1);
%                 bw(j) = bw(j-1);
%             else
%                 SideLobe(j) = MainLobe(j); % fallback for very first
%                 ind(j) = El_ind;
%                 bw(j) = 0;
%             end
%         else
%             % Pick 2nd peak if available, otherwise 1st
%             pick = min(2, length(peaks));
%             SideLobe(j) = peaks(pick);
%             ind(j) = peakIdx(pick);
%             bw(j) = (90 - abs(El(ind(j)))) * 2;
%         end
% 
%         % === FWHM ===
%         if El_Elec >= 20
%             ElrotBand = find(El >= 80 & El <= 90);
%         elseif El_Elec < 20 && El_Elec > 10
%             ElrotBand = find(El >= 60 & El <= 90);
%         else
%             ElrotBand = find(El >= 40 & El <= 90);
%         end
% 
%         MLrot(j) = Vbp_rot(El_ind_rot, j);
%         half_max = 10*log10((10.^(MLrot(j)/10)/2));
%         above_half_max = find(Vbp_rot(ElrotBand,j) >= half_max)';
%         below_half_max = find(Vbp_rot(ElrotBand,j) <= half_max)';
% 
%         if ~isempty(above_half_max) && ~isempty(below_half_max)
%             el_above = ElrotBand(above_half_max(1));
%             el_below = ElrotBand(below_half_max(end));
%             diff = (El(el_above) + El(el_below)) / 2;
%             FWHM(j) = (90 - diff) * 2;
%         else
%             FWHM(j) = NaN;
%         end
%     end
% else
%     % ===== General array case =====
%     for j = 1:length(Az)
%         MainLobe(j) = Vbp(El_ind, j);
% 
%         [peaks, peakIdx] = findpeaks(Vbp(:, j), 'NPeaks', 3, 'SortStr', 'descend');
% 
%         if isempty(peaks)
%             if j > 1
%                 SideLobe(j) = SideLobe(j-1);
%                 ind(j) = ind(j-1);
%                 bw(j) = bw(j-1);
%             else
%                 SideLobe(j) = MainLobe(j);
%                 ind(j) = El_ind;
%                 bw(j) = 0;
%             end
%         else
%             if El_Elec == 90
%                 pick = 1;
%             else
%                 pick = min(2, length(peaks));
%             end
%             SideLobe(j) = peaks(pick);
%             ind(j) = peakIdx(pick);
%             bw(j) = (90 - abs(El(ind(j)))) * 2;
%         end
% 
%         % === FWHM ===
%         if El_Elec >= 20
%             ElrotBand = find(El >= 80 & El <= 90);
%         elseif El_Elec < 20 && El_Elec > 10
%             ElrotBand = find(El >= 60 & El <= 90);
%         else
%             ElrotBand = find(El >= 40 & El <= 90);
%         end
% 
%         MLrot(j) = Vbp_rot(El_ind_rot, j);
%         half_max = 10*log10((10.^(MLrot(j)/10)/2));
%         above_half_max = find(Vbp_rot(ElrotBand,j) >= half_max)';
%         below_half_max = find(Vbp_rot(ElrotBand,j) <= half_max)';
% 
%         if ~isempty(above_half_max) && ~isempty(below_half_max)
%             el_above = ElrotBand(above_half_max(1));
%             el_below = ElrotBand(below_half_max(end));
%             diff = (El(el_above) + El(el_below)) / 2;
%             FWHM(j) = (90 - diff) * 2;
%         else
%             FWHM(j) = NaN;
%         end
%     end
% end

% %% Handle NaNs or zeros in FWHM: robust linear half-power + closest-value fallback
% % This section now:
% %  - converts the slice to linear scale,
% %  - computes half-power = ML_lin / 2,
% %  - finds the closest sample to the half-power on the left and right of the peak,
% %  - returns the angular width between those two elevations.
% for j = 1:length(FWHM)
%     if isnan(FWHM(j)) || FWHM(j) == 0
%         % Choose the cut:
%         if length(y) == 1
%             % single-element: use full elevation slice
%             cutPattern_dB = Vbp(:, j);
%         else
%             % multi-element: use rotated slice at 90deg
%             cutPattern_dB = Vbp_rot(:, j);
%         end
% 
%         % convert to linear
%         cutPattern_lin = 10.^(cutPattern_dB / 10);
% 
%         % main-lobe in linear domain and index
%         [ML_lin, MLidx] = max(cutPattern_lin);
% 
%         % if ML_lin is zero (shouldn't happen), skip
%         if ML_lin <= 0
%             FWHM(j) = 0;
%             continue;
%         end
% 
%         % half power (linear)
%         half_lin = ML_lin / 2;
% 
%         % Left side: segment from start to peak
%         left_segment = cutPattern_lin(1:MLidx);
%         % find closest value on left to half_lin
%         [~, leftRel] = min(abs(left_segment - half_lin));
%         leftIdx = leftRel; % absolute index in full vector
% 
%         % Right side: segment from peak to end
%         right_segment = cutPattern_lin(MLidx:end);
%         [~, rightRel] = min(abs(right_segment - half_lin));
%         rightIdx = MLidx + rightRel - 1;
% 
%         % Ensure indices are within bounds
%         leftIdx = max(1, min(length(El), leftIdx));
%         rightIdx = max(1, min(length(El), rightIdx));
% 
%         % Compute FWHM as angular separation (deg)
%         FWHM_val = El(rightIdx) - El(leftIdx);
% 
%         % if computed width is negative or zero, set to 0
%         if isempty(FWHM_val) || ~isfinite(FWHM_val) || FWHM_val < 0
%             FWHM(j) = 0;
%         else
%             FWHM(j) = FWHM_val;
%         end
%     end
% end
% 
% %% Pack outputs
% MLS_data.MainLobe = MainLobe;
% MLS_data.SideLobe = SideLobe;
% MLS_data.ind = ind;
% MLS_data.bw = bw;
% MLS_data.FWHM = FWHM;
% MLS_data.skyG = skyG;
% MLS_data.MLrot = MLrot;
% 
% end



% 
% function MLS_data = MSL_extractor(Vbp,Az_Elec,El_Elec,Az,El,y)
% %Main Lobe and Side Lobe Level extractor
% %   This functions retrieves the ML and SL from a beam pattern array. It
% %   also extracts the beamwidth of sidelobes.
% 
% %Input parameters
% %Vpb: Array beam pattern [dBi]
% %El_elec: Electronic Elevation Steering Angle
% %Az: Azimuth vector
% %El: elevation vector
% %y: y-coordinates (this is to check for condition if array is linear them
% %we switch to an if statement for algorith correction. An issue was
% %encountered for the linear array while calculating this function, fix was
% %implemented.
% 
% %Output parameters (All parameters are with elevation cut slices and performing azimuth scans)
% %MainLobe: Main lobe angular magnitude
% %SideLobe: Side lobe angular magnitude
% %ind: indices for side lobe values
% %bw: Side lobe angular magnitude beamwidth
% %FWHM: full Width Half Maximum [degrees]
% %skyG: sky gain average [dBi] for 0 to 90 degrees elevation
% 
% % Adjusted Sky Gain Calculation for Northern Hemisphere
% northern_hemisphere_indices = find(El >= 0 & El <= 90); % Extract indices where El is between 0 and 90 degrees
% 
% Vuhf_northern = Vbp(northern_hemisphere_indices, :); % Extract corresponding Vuhf values
% Vuhf_N_lin=10.^(Vuhf_northern/10);
% El_rad=deg2rad(El(northern_hemisphere_indices));
% 
% % cos_weight=cos(El_rad);
% cos_weight=sin(El_rad);
% % Apply cosine weighting across the rows (elevation)
% weighted_Vbp = Vuhf_N_lin .* cos_weight(:);
% % Calculate the average over the whole array
% average_Vbp = mean(weighted_Vbp(:));  % Final average
% skyG=10*log10(pi*average_Vbp/2); %UHF sky gain average [dBi] for 0 to 90 degrees elevation
% 
% 
% El_ind=find(El==El_Elec); %elevation index
% 
% 
% SideLobe=zeros(1,length(Az));% Initialize SideLobe array
% 
% 
% ind=SideLobe;% Initialize ind array
% bw=SideLobe;% Initialize bw array
% MainLobe=SideLobe;% Initialize MainLobe array
% 
% FWHM = SideLobe; % Initialize FWHM array
% MLrot=SideLobe;
% SideLobeUU=zeros(3,length(Az));% Initialize array
% indUU=SideLobeUU;% Initialize array
% bwUU=indUU;% Initialize array
% 
% 
% ax1 = rotz(Az_Elec)*roty(-(90-El_Elec)); %axis parameter for rotation
% Vbp_rot = rotpat(Vbp,Az,El,ax1); %new rotated beam pattern
% El_ind_rot=find(El==90); %elevation index
% 
% %If statement for linear array calculations
% if all(y==0)
%     for j = 1:length(Az)
% 
%    MainLobe(j) = Vbp(El_ind, j);
% 
%     % Check if SideLobeVHF, indVHF, and bwVHF are empty at index j
%     if isempty(SideLobe(j)) || isempty(ind(j)) || isempty(bw(j))
%         % Assign value from previous index
%         SideLobe(j) = SideLobe(j-1);
%         ind(j) = ind(j-1);
%         bw(j) = (90 - abs(El(ind(j-1)))) * 2;
%     else
%         % Otherwise, proceed with findpeaks
%         if El_Elec == 90
%             [peaks, peak_indices] = findpeaks(Vbp(:, j), 'NPeaks', 1, 'SortStr', 'descend');
% 
%             if ~isempty(peaks) && ~isempty(peak_indices)
%                 SideLobe(j) = peaks(1);
%                 ind(j) = peak_indices(1);
%                 bw(j) = (90 - abs(El(ind(j)))) * 2;
% 
%             else
%                 SideLobe(j) = SideLobe(j-1);
%                 ind(j) = ind(j-1);
%                 bw(j) = bw(j-1);
% 
%             end
%         elseif MainLobe(j) == max(Vbp(:, j)) || El_Elec < 90
%             [peaks, peak_indices] = findpeaks(Vbp(:, j), 'NPeaks', 3, 'SortStr', 'descend');
% 
%             if ~isempty(peaks) && ~isempty(peak_indices)
%                 a = min(2, length(peaks));
%                 SideLobe(j) = peaks(a);
%                 ind(j) = peak_indices(a);
%                 bw(j) = (90 - abs(El(ind(j)))) * 2;
% 
%             else
%                 SideLobe(j) = SideLobe(j-1);
%                 ind(j) = ind(j-1);
%                 bw(j) = bw(j-1);
% 
%             end
%         elseif MainLobe(j) < max(Vbp(:, j)) || El_Elec < 90
%             [peaks, peak_indices] = findpeaks(Vbp(:, j), 'NPeaks', 1, 'SortStr', 'descend');
% 
%             if ~isempty(peaks) && ~isempty(peak_indices)
%                 SideLobe(j) = peaks(1);
%                 ind(j) = peak_indices(1);
%                 bw(j) = (90 - abs(El(ind(j)))) * 2;
% 
%             else
%                 SideLobe(j) = SideLobe(j-1);
%                 ind(j) = ind(j-1);
%                 bw(j) = bw(j-1);
% 
%             end
%         end
%     end
% 
%      % Calculate FWHM
%     if El_Elec >=20
%         ElrotBand=find(El >= 80 & El <= 90);
%     elseif El_Elec<20 || El_Elec>10
%         ElrotBand=find(El >= 60 & El <= 90);
%     elseif El_Elec<=10
%         ElrotBand=find(El >= 40 & El <= 90);
%     end
%     MLrot(j) = Vbp_rot(El_ind_rot, j);
%         % Calculate FWHM
%         half_max = 10*log10((10.^(MLrot(j)/10)/2));
%         % Find the indices where the value is just above and below half_max
%         above_half_max = find(Vbp_rot(ElrotBand,j) >= half_max)';
%         below_half_max=  find(Vbp_rot(ElrotBand,j) <= half_max)';
%         if ~isempty(above_half_max) || ~isempty(below_half_max)
%             el_above = ElrotBand((above_half_max(1)));
% 
%         if ~isempty(below_half_max) && below_half_max(end) > 0
%             el_below = ElrotBand(below_half_max(end));
%         else
%             el_below = NaN; % Handle the case where below_half_max is empty or invalid
%         end
% 
%         if ~isnan(el_below)
%             diff = (El(el_above) + El(el_below)) / 2;
%             FWHM(j) = (90 - diff) * 2;
%         else
%             FWHM(j) = NaN; % Set FWHM to NaN if el_below is invalid
%         end
%         else
%             FWHM(j) = NaN; % If no values are above half_max, set FWHM to NaN
%         end
% 
% 
%     end
% %If statement for other type of arrays
% else
% 
%     for j = 1:length(Az)
%         MainLobe(j) = Vbp(El_ind, j);
% 
%         if El_Elec == 90
%             [SideLobe(j), ind(j)] = findpeaks(Vbp(:, j), 'NPeaks', 1, 'SortStr', 'descend');
% 
%             bw(j) = (90 - abs(El(ind(j)))) * 2;
%         elseif MainLobe(j) == max(Vbp(:, j)) || El_Elec < 90
%             [SideLobeUU(:, j), indUU(:, j)] = findpeaks(Vbp(:, j), 'NPeaks', 3, 'SortStr', 'descend');
% 
%             bwUU(:, j) = (90 - abs(El(indUU(:, j)))) * 2;
%             a = 2;
%             SideLobe(j) = SideLobeUU(a, j);
%             ind(j) = indUU(a, j);
%             bw(j) = bwUU(a, j);
%         elseif MainLobe(j) < max(Vbp(:, j)) || El_Elec < 90
%             [SideLobe(j), ind(j)] = findpeaks(Vbp(:, j), 'NPeaks', 1, 'SortStr', 'descend');
% 
%             bw(j) = (90 - abs(El(ind(j)))) * 2;
%         end
% 
% 
% 
%         % Calculate FWHM
%         if El_Elec >=20
%             ElrotBand=find(El >= 80 & El <= 90);
%         elseif El_Elec<20 || El_Elec>10
%             ElrotBand=find(El >= 60 & El <= 90);
%         elseif El_Elec<=10
%             ElrotBand=find(El >= 40 & El <= 90);
%         end
%         MLrot(j) = Vbp_rot(El_ind_rot, j);
%         % Calculate FWHM
%         half_max = 10*log10((10.^(MLrot(j)/10)/2));
%         % Find the indices where the value is just above and below half_max
%         above_half_max = find(Vbp_rot(ElrotBand,j) >= half_max)';
%         below_half_max=  find(Vbp_rot(ElrotBand,j) <= half_max)';
%         if ~isempty(above_half_max) || ~isempty(below_half_max)
%             el_above = ElrotBand((above_half_max(1)));
% 
%         if ~isempty(below_half_max) && below_half_max(end) > 0
%             el_below = ElrotBand(below_half_max(end));
%         else
%             el_below = NaN; % Handle the case where below_half_max is empty or invalid
%         end
% 
%         if ~isnan(el_below)
%             diff = (El(el_above) + El(el_below)) / 2;
%             FWHM(j) = (90 - diff) * 2;
%         else
%             FWHM(j) = NaN; % Set FWHM to NaN if el_below is invalid
%         end
%         else
%             FWHM(j) = NaN; % If no values are above half_max, set FWHM to NaN
%         end
% 
% 
%     end
% end
% 
% valid_FWHM = FWHM(~isnan(FWHM)); % Extract valid (non-NaN) values
% if ~isempty(valid_FWHM) % Check if there are valid values
%     FWHM(isnan(FWHM)) = mean(valid_FWHM); % Replace NaNs with mean of valid values
% else
%     FWHM(:) = 0; % If all values are NaN, set FWHM to zero (or another fallback value)
% end
% 
% 
% 
% 
% 
% 
% 
% 
% 
% MLS_data.MainLobe=MainLobe;
% MLS_data.SideLobe=SideLobe;
% MLS_data.ind=ind;
% MLS_data.bw=bw;
% MLS_data.FWHM=FWHM;
% MLS_data.skyG=skyG;
% MLS_data.MLrot=MLrot;
% end