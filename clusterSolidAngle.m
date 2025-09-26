function k = clusterSolidAngle(V_phithetaU, phiU, thetaU, plotFlag)
% Beam Pattern Analysis Function
% Identifies clusters in V_phithetaU and retrieves azimuth and elevation
% endpoints for each cluster.
% 
% INPUT:
%   V_phithetaU - 2D Beam Pattern Matrix in phitheta format
%   phiU, thetaU - Phi and Theta vectors from azel2phithetapat conversion
%   plotFlag    - 'YES' to produce plot, 'NO' to skip plotting
%   Az, El      - Azimuth and Elevation vectors for conversion

% ------------------------
% Step 1: Label Clusters
% ------------------------
binaryMask = V_phithetaU > 0;               % Mask for positive values
[labels, numClusters] = bwlabel(binaryMask, 8); % 8-connectivity

% Initialize vectors to store the azimuth and elevation values
AzElstart_vec = [];  % To store AzElstart values for all clusters
AzElend_vec = [];    % To store AzElend values for all clusters
az_start = [];
el_start = [];
az_end = [];
el_end = [];

% ------------------------
% Step 2: Retrieve Phitheta Endpoints
% ------------------------
clusterProps = regionprops(labels, 'BoundingBox', 'Centroid', 'PixelIdxList');

% fprintf('Cluster Analysis Results:\n');
for k = 1:numClusters
    bbox = clusterProps(k).BoundingBox; % [x, y, width, height]
    centroid = clusterProps(k).Centroid;
    
    % Phitheta endpoints
    phi_start_idx = max(1, floor(bbox(1)));
    phi_end_idx   = min(ceil(bbox(1) + bbox(3)), length(phiU));
    
    theta_start_idx = max(1, floor(bbox(2)));
    theta_end_idx   = min(ceil(bbox(2) + bbox(4)), length(thetaU));

    % Map indices to actual phi and theta values
    phi_start = phiU(phi_start_idx);
    phi_end   = phiU(phi_end_idx);
    
    theta_start = max(0, thetaU(theta_start_idx));  % Ensure >= 0
    theta_end   = min(180, thetaU(theta_end_idx)); % Ensure <= 180

    % Convert back to Azimuth and Elevation
    AzElstart = phitheta2azel([phi_start; theta_start]);
    AzElend   = phitheta2azel([phi_end; theta_end]);
    
    % Append results to the vectors
    AzElstart_vec = [AzElstart_vec; AzElstart]; % Add AzElstart to the vector
    AzElend_vec   = [AzElend_vec; AzElend];     % Add AzElend to the vector
    az_start = [az_start; AzElstart(1)];        % Add az_start to the vector
    el_start = [el_start; AzElstart(2)];        % Add el_start to the vector
    az_end = [az_end; AzElend(1)];              % Add az_end to the vector
    el_end = [el_end; AzElend(2)];              % Add el_end to the vector
    
    % % Output the cluster analysis
    % fprintf('Cluster %d: Azimuth [%4.2f, %4.2f], Elevation [%4.2f, %4.2f], Centroid (%.2f, %.2f)\n', ...
    %         k, az_start(end), az_end(end), el_start(end), el_end(end), centroid(1), centroid(2));
end
% omegatest = solidangle([az_start';az_end'],[el_start';el_end']);
% ------------------------
% Step 3: Visualization (Conditional)
% ------------------------
if nargin < 4 || strcmpi(plotFlag, 'YES')
    
    % Limit the data to the first 181 elevation values
    V_newU = V_phithetaU(:, 1:181);  % Only keep data for elevation angles from 0° to 180°
    
    % Plotting the beam pattern
    imagesc(phiU(1:181), thetaU, V_newU);  % Create the image plot
    colorbar;  % Add colorbar
    xlabel('Azimuth');  % Label x-axis as Azimuth
    ylabel('Elevation');  % Label y-axis as Elevation
    
    % Set y-axis direction to normal (0° at the bottom)
    set(gca, 'YDir', 'normal');
    
    % Custom tick marks and labels for y-axis
    set(gca, 'YTick', [0, 45, 90, 135, 180]);  % Set custom ticks on the y-axis
    set(gca, 'YTickLabel', {'0', '45', '90', '135', '180'});  % Label the ticks appropriately
    
    % Plot bounding boxes around clusters
    hold on;
    for k = 1:numClusters
        % Get the bounding box coordinates
        bbox = clusterProps(k).BoundingBox;
        
        % Plot a rectangle around each cluster
        rectangle('Position', bbox, 'EdgeColor', 'g', 'LineWidth', 2);
    end
    hold off;
    
    % Add title to the plot
    title('SL>MLhp: Sources of contamination');
    
end
end
