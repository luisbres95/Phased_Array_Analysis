function SLhp_V1 = SLHP(Vbp, Az, Az_Elec, El, El_Elec, y)

    dAz = 1; % azimuth array step
    El_ind = find(El == El_Elec); % Elevation index
    MLhp = zeros(1, length(Az));
    MLhp_lin = MLhp;
    MainLobe = zeros(1, length(Az)); % Initialize MainLobe array
    Vbp_TP_lin = zeros(1, length(Az));

    theta_int = El + 90;
    theta_rad = deg2rad(theta_int); % Convert elevation angles to radians for integration
    Vbp_new = zeros(length(El), length(Az));
    Vbp_new_lin = Vbp_new;

    Az_360 = mod(Az, 360);
    Az_rad = deg2rad(Az_360);
    El_ind_rot = find(El == El_Elec);
    El_Elec1 = 10;
    [F1, Fvec] = FWHM_calc(Vbp, El_ind_rot, El_Elec1, Az, El);
    FWHM = Fvec;

    % --- Main lobe suppression ---
    for j = 1:length(Az)
        MainLobe(j) = Vbp(El_ind, j);
        MLhp(j) = 10 * log10((10.^((MainLobe(j)) / 10) / 2)); % dBi scale

        Vbp_new(:, j) = Vbp(:, j); % Copy the original slice
        Vbp_new(Vbp_new(:, j) < MLhp(j), j) = eps;
        Vbp_new(max(1, El_ind - ceil(FWHM(j))):min(length(El), El_ind + ceil(FWHM(j))), j) = eps;

        MLhp_lin(j) = (10.^((MainLobe(j)) / 10) / 2); % Linear scale
        linear_diff = 10.^(Vbp_new(Vbp_new(:, j) > eps, j) / 10) - MLhp_lin(j);
        Vbp_new(Vbp_new(:, j) > eps, j) = 10 * log10(max(linear_diff, eps));

        Vbp_new_lin(:, j) = 10.^(Vbp_new(:, j) / 10);
        Vbp_new_lin(Vbp_new_lin == 1) = eps;
        Vbp_TP_lin(j) = trapz(theta_rad, Vbp_new_lin(:, j)); % Power density over theta
    end

    Vbp_TP = 10 * log10(Vbp_TP_lin);
    Vbp_TP(Vbp_TP < 0) = 0;

    % --- Cluster count ---
    [V_phithetaU, phiU, thetaU] = azel2phithetapat(Vbp_new, Az, El);
    V_phithetaU(V_phithetaU == eps) = 0;
    V_phithetaU(V_phithetaU > 0) = 1;
    numClusters = clusterSolidAngle(V_phithetaU, phiU, thetaU, 'NO');

    if isempty(numClusters)
        SLhp_sum = 0;
    else
        SLhp_sum = numClusters;
    end

    Vbp_TP_Az_lin = trapz(Az, Vbp_TP_lin);

    % --- Solid angle of sidelobes ---
    El_rad = deg2rad(El); % Elevation in radians
    Az_rad = deg2rad(Az); % Azimuth in radians
    delta_el = mean(diff(El_rad));
    delta_az = mean(diff(Az_rad));
    Vbp_lin_solid = Vbp_new_lin;
    Vbp_lin_solid(Vbp_lin_solid == eps) = 0;
    Vbp_lin_solid(Vbp_lin_solid > 0) = 1;
    cos_weight = cos(El_rad); % Cosine weighting for elevation
    Omega_sidelobe = sum(cos_weight .* sum(Vbp_lin_solid, 1)) * delta_el * delta_az;

    % --- MLC ratio calculation ---
    Vbp_lin = 10.^(Vbp / 10); % Full pattern linear
    % Masks for clutter vs mainlobe
    clutter_mask = Vbp_new_lin == eps;
    mainlobe_mask = ~clutter_mask;

    dOmega = (cos_weight' * ones(1, length(Az))) * delta_el * delta_az; % Solid angle matrix

    % Clutter average
    clutter_field = Vbp_lin .* clutter_mask;
    avg_clutter = sum(clutter_field(:) .* dOmega(:)) / sum(dOmega(clutter_mask));

    % Main lobe average
    mainlobe_field = Vbp_lin .* mainlobe_mask;
    avg_mainlobe = sum(mainlobe_field(:) .* dOmega(:)) / sum(dOmega(mainlobe_mask));

    % MLC ratio in dB
    MLC_avg_dB = 10 * log10(avg_mainlobe / avg_clutter);

    % --- Store outputs ---
    SLhp_V1.SLhp_sum = SLhp_sum;
    SLhp_V1.Omega_sidelobe = Omega_sidelobe;
    SLhp_V1.Vbp_TP = Vbp_TP;
    SLhp_V1.Vbp_TP_Az_lin = Vbp_TP_Az_lin;
    SLhp_V1.MLC_avg_dB = MLC_avg_dB;

end


% function SLhp_V1 = SLHP(Vbp, Az, Az_Elec, El, El_Elec, y)
% 
%     dAz = 1; % azimuth array step
%     El_ind = find(El == El_Elec); % Elevation index
%     MLhp = zeros(1, length(Az));
%     MLhp_lin = MLhp;
%     MainLobe = zeros(1, length(Az)); % Initialize MainLobe array
%     Vbp_TP_lin = zeros(1, length(Az));
% 
%     theta_int = El + 90;
%     theta_rad = deg2rad(theta_int); % Convert elevation angles to radians for integration
%     Vbp_new = zeros(length(El), length(Az));
%     Vbp_new_lin = Vbp_new;
% 
%     Az_360 = mod(Az, 360);
%     Az_rad = deg2rad(Az_360);
%     El_ind_rot=find(El==El_Elec);
%     El_Elec1=10;
%     [F1,Fvec]=FWHM_calc(Vbp,El_ind_rot,El_Elec1,Az,El);
%     FWHM=Fvec;
%     for j = 1:length(Az)
%         MainLobe(j) = Vbp(El_ind, j);
%         MLhp(j) = 10 * log10((10.^((MainLobe(j)) / 10) / 2)); % dBi scale
% 
%         Vbp_new(:, j) = Vbp(:, j); % Copy the original slice to Vbp_new
%         Vbp_new(Vbp_new(:, j) < MLhp(j), j) = eps; % Apply condition only to column j
%         Vbp_new(max(1, El_ind - ceil(FWHM(j))):min(length(El), El_ind + ceil(FWHM(j))), j) = eps;
% 
%         MLhp_lin(j) = (10.^((MainLobe(j)) / 10) / 2); % Linear scale
%         linear_diff = 10.^(Vbp_new(Vbp_new(:, j) > eps, j) / 10) - MLhp_lin(j);
%         Vbp_new(Vbp_new(:, j) > eps, j) = 10 * log10(max(linear_diff, eps));
%         % % % 
%         Vbp_new_lin(:, j) = 10.^(Vbp_new(:, j) / 10);
%         Vbp_new_lin(Vbp_new_lin == 1) = eps;
%         Vbp_TP_lin(j) = trapz(theta_rad, Vbp_new_lin(:, j)); % Power density over theta
%     end
% 
%     Vbp_TP = 10 * log10(Vbp_TP_lin);
%     Vbp_TP(Vbp_TP < 0) = 0;
% 
%     % Convert to spherical coordinates
%     [V_phithetaU, phiU, thetaU] = azel2phithetapat(Vbp_new, Az, El);
% 
%     V_phithetaU(V_phithetaU == eps) = 0;
%     V_phithetaU(V_phithetaU > 0) = 1;
%     numClusters= clusterSolidAngle(V_phithetaU, phiU, thetaU, 'NO');
% 
%     if isempty(numClusters)
%     SLhp_sum = 0;
%     else
%         SLhp_sum = numClusters;
%     end
%     Vbp_TP_Az_lin = trapz(Az, Vbp_TP_lin);
%    % Compute solid angle of sidelobes using direct integration 
%    % Convert elevation and azimuth angles to radians
%     El_rad = deg2rad(El); % Elevation in radians
%     Az_rad = deg2rad(Az); % Azimuth in radians
%     % Compute angular spacings
%     delta_el = mean(diff(El_rad)); % Elevation spacing (radians)
%     delta_az = mean(diff(Az_rad)); % Azimuth spacing (radians)
%     % Compute solid angle contribution using cosine weighting
%     Vbp_lin_solid=Vbp_new_lin;
%     Vbp_lin_solid(Vbp_lin_solid==eps)=0;
%     Vbp_lin_solid(Vbp_lin_solid>0)=1; 
%     % Apply cosine weighting and sum over all elements
%     cos_weight = cos(El_rad); % Cosine weighting for elevation
%     Omega_sidelobe = sum(cos_weight .* sum(Vbp_lin_solid, 1)) * delta_el * delta_az;
%     % Store outputs in a structured variable
%     SLhp_V1.SLhp_sum = SLhp_sum;
%     SLhp_V1.Omega_sidelobe = Omega_sidelobe;   
% end
