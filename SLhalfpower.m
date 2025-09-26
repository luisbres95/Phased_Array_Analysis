function SLhp_struct = SLhalfpower(Vbp, Az, Az_Elec, El, El_Elec, y)

    El_ind = find(El == El_Elec); % Elevation index
    Az_ind = find(Az == Az_Elec); % Azimuth index

    Vbp_new = zeros(length(El), length(Az));
    Vbp_new_lin = Vbp_new;

    MLS_data = MSL_extractor(Vbp, Az_Elec, El_Elec, Az, El, y);
    FWHM = MLS_data.FWHM;

    Vbp_TP_lin = zeros(1, length(Az));
    theta_rad = deg2rad(El); % Elevation (theta) in radians

    ax1 = rotz(0)*roty(-(90-El_Elec)); %axis parameter for rotation
    Vbp_rot = rotpat(Vbp,Az,El,ax1); %new rotated beam pattern
    El_ind_rot=find(El == 90); %elevation index

    Vbp_new = Vbp_rot; %Copy BP
    deg_per_idx = mean(diff(El)); % degrees per index (assuming uniform grid)
    for j = 1:length(Az)
        MainLobe = Vbp_rot(El_ind_rot, j);
        MLhp = 10 * log10((10.^((MainLobe) / 10) / 2)); % half-power main lobe

        
        Vbp_new(Vbp_new(:, j) < MLhp, j) = eps; %Suppress values <MLhp

        half_bw = round(FWHM(j) / (deg_per_idx)); % FWHM → indices

        el_start = max(1, El_ind_rot - half_bw);
        el_end = El_ind_rot;
        Vbp_new(el_start:el_end, j) = eps; %Suppress ML values

        Vbp_new_lin(:, j) = 10.^(Vbp_new(:, j) / 10);
        Vbp_new_lin(Vbp_new_lin == 1) = eps;

        Vbp_TP_lin(j) = trapz(theta_rad, Vbp_new_lin(:, j) .* cos(theta_rad)');
        
    end
    % Inverse rotation matrix:
    ax1_inv = roty(90 - El_Elec) * rotz(0);  % Inverse = reverse order + reverse angles
    % Rotate clutter pattern back to original grid
    Vbp_new_lin_back = rotpat(Vbp_new_lin, Az, El, ax1_inv);

    Vbp_TP = 10 * log10(Vbp_TP_lin);
    Vbp_TP(Vbp_TP < 0) = 0;

    % Solid angle cluster count
    [V_phithetaU, phiU, thetaU] = azel2phithetapat(Vbp_new, Az, El);
    V_phithetaU(V_phithetaU == eps) = 0;
    V_phithetaU(V_phithetaU > 0) = 1;
    numClusters = clusterSolidAngle(V_phithetaU, phiU, thetaU, 'NO');
    SLhp_sum = 0;
    if ~isempty(numClusters)
        SLhp_sum = numClusters;
    end

    Vbp_TP_Az_lin = trapz(Az, Vbp_TP_lin);

    % -------------------------------------------------------------------------
    % NEW SECTION: MLC dΩ Integration Calculations
    % -------------------------------------------------------------------------
    
    Vbp_lin = 10.^(Vbp_rot / 10); % Convert full pattern to linear scale
    Vbp_clutter_lin = Vbp_lin;

    for j = 1:length(Az)
        half_bw = round(FWHM(j) / (deg_per_idx)); % FWHM → indices
        el_start = max(1, El_ind_rot - half_bw);
        el_end = El_ind_rot;
        Vbp_clutter_lin(el_start:el_end, j) = 0; % Suppress main lobe
        
    end

    
    
    % Rotate clutter pattern back to original grid
    Vbp_clutter_lin_back = rotpat(Vbp_clutter_lin, Az, El, ax1_inv);
    clutter_mask = Vbp_clutter_lin_back > 0;
    mainlobe_mask = ~clutter_mask;

    % Convert angles to radians
    El_rad = deg2rad(El);
    Az_rad = deg2rad(Az);
    delta_el = mean(diff(El_rad));
    delta_az = mean(diff(Az_rad));

    cos_weight = cos(El_rad);
    [CW_mat, ~] = meshgrid(cos_weight, Az);
    CW_mat = CW_mat';

    dOmega = CW_mat * delta_el * delta_az;

    % Clutter average
    Vbp_lin1 = 10.^(Vbp / 10);
    clutter_field = Vbp_lin1 .* clutter_mask;
    numerator_clutter = sum(clutter_field(:) .* dOmega(:));
    Omega_clutter = sum(clutter_mask(:) .* dOmega(:));
    avg_clutter = numerator_clutter / Omega_clutter;

    % Main lobe average
    mainlobe_field = Vbp_lin1 .* mainlobe_mask;
    numerator_mainlobe = sum(mainlobe_field(:) .* dOmega(:));
    Omega_mainlobe = sum(mainlobe_mask(:) .* dOmega(:));
    avg_mainlobe = numerator_mainlobe / Omega_mainlobe;

    %Beam Pattern Average
    avg_BP=sum(Vbp_lin1(:).*dOmega(:))/sum(dOmega(:));

    % MLC ratio
    MLC_avg = avg_mainlobe / avg_clutter;
    MLC_avg_dB = 10 * log10(MLC_avg);

    %MLB ratio
    MLB_avg=avg_mainlobe/avg_BP;
    MLB_avg_dB=10*log10(MLB_avg);
    % -------------------------------------------------------------------------

    % Compute solid angle of sidelobes using cosine weighting
    Vbp_lin_solid = Vbp_new_lin_back;
    Vbp_lin_solid(Vbp_lin_solid == eps) = 0;
    Vbp_lin_solid(Vbp_lin_solid > 0) = 1;
    cos_weight = cos(El_rad);
    Omega_sidelobe = sum(cos_weight .* sum(Vbp_lin_solid, 1)) * delta_el * delta_az;

    % Outputs
    SLhp_struct.SLhp_sum = SLhp_sum;
    SLhp_struct.Vbp_TP = Vbp_TP;
    SLhp_struct.Vbp_TP_Az_lin = Vbp_TP_Az_lin;
    SLhp_struct.Vbp_new = Vbp_new;
    SLhp_struct.Vbp_new_lin = Vbp_new_lin;
    SLhp_struct.Omega_sidelobe = Omega_sidelobe;
    SLhp_struct.MLC_avg_dB = MLC_avg_dB;
    SLhp_struct.MLB_avg_dB=MLB_avg_dB;
    Vbp_back=10*log10(Vbp_clutter_lin_back);
    SLhp_struct.Vbp_back=Vbp_back;
end
