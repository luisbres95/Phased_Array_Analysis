function yagi_near_field_beam_pattern()
    
    clc
    % Constants
    c = 3e8; % Speed of light in m/s
    f = 435e6; % Operating frequency in Hz
    lambda = c / f; % Wavelength in meters
    k = 2 * pi / lambda; % Wave number
    
    % Conversion factor: inches to meters
    inches_to_meters = 0.0254;
    
    % Yagi-Uda Antenna Parameters (From Datasheet)
    % Element lengths (converted from inches to meters)
    R1 = 13.687 * inches_to_meters;  % Reflector length
    E1 = 13.625 * inches_to_meters;  % Driven element length
    D1 = [12.625, 12.250, 11.937, 11.750, 11.531, 11.375] * inches_to_meters; % Directors
    
    % Element spacings (converted from inches to meters)
    R1s = 2.562 * inches_to_meters;  % Reflector spacing
    D2s = [2.438, 6.313, 8.562, 9.938, 9.75, 9.437] * inches_to_meters; % Director spacings
    
    % Number of elements
    N = 8; % Reflector, Driven, and 6 Directors
    
    % Positions of the elements along the z-axis
    z_pos = cumsum([0, R1s, D2s]);
    z_pos = z_pos - z_pos(2); % Center driven element at 0
    
    % Element lengths array
    L_elements = [R1, E1, D1];
    
    % Current distribution function (sinusoidal approximation)
    I = @(z_positions, L_elems) sin(k * (L_elems/2 - abs(z_positions)));
    
    % Frequency shift parameters (empirical)
    freq_shift_factor = 0.98 - 0.005*(N-2);
    lambda_res = lambda * freq_shift_factor;
    k_res = 2*pi/lambda_res;
    
    fprintf('Resonant wavelength with %d elements: %.4f m (shifted by %.2f%%)\n', ...
            N, lambda_res, (1-freq_shift_factor)*100);
    
    % Simulation parameters
    theta = linspace(-pi, pi, 181); % Azimuth angles (rad)
    phi = linspace(0, pi, 91);      % Elevation angles (rad)
    r = 2*max(z_pos);               % Observation distance (near field)
    
    % Discretize each dipole for current distribution (21 segments per dipole)
    num_segments = 21;
    z_segments = linspace(-1, 1, num_segments); % Normalized position along dipole
    
    % Initialize field matrices
    [Theta, Phi] = meshgrid(theta, phi);
    E_total = zeros(size(Theta));
    
    % Main calculation loop - process each element
    for n = 1:N
        L = L_elements(n);       % Length of current element
        z_center = z_pos(n);     % Position of current element
        
        % Calculate current distribution for this element
        if n == 2 % Driven element
            I_n = I(z_segments*L/2, L); % Full sinusoidal distribution
            phase_shift = 0;            % No phase shift for driven element
            current_scale = 1.0;        % Full current magnitude
        else % Parasitic elements
            % Approximate induced current (scaled and phase shifted)
            current_scale = 0.6;        % Reduced current magnitude
            if n == 1 % Reflector
                phase_shift = pi/2;     % +90° phase shift for reflector
            else      % Directors
                phase_shift = -pi/4;    % -45° phase shift for directors
            end
            I_n = current_scale * abs(I(z_segments*L/2, L)) * exp(1j*phase_shift);
        end
        
        % Integrate contributions from all segments of this element
        for seg = 1:num_segments
            % Position of this segment along the dipole
            z_seg = z_center + z_segments(seg)*L/2;
            
            % Calculate distance from segment to observation point
            rn = sqrt(r^2 + z_seg^2 - 2*r*z_seg*sin(Theta).*cos(Phi));
            
            % Calculate field contribution from this segment
            En_seg = (cos(pi*L/lambda_res * cos(Theta)) - cos(pi*L/lambda_res)) ./ sin(Theta);
            En_seg(isnan(En_seg)) = 0; % Handle division by zero
            
            % Weight by current and add phase/propagation effects
            E_total = E_total + I_n(seg) * En_seg .* exp(-1j*k_res*rn) ./ rn;
        end
    end
    
    % Normalize and convert to dB scale
    E_total = abs(E_total);
    Emax=max(E_total(:));
    
    E_db = 10*log10(E_total);
    % E_db(E_db < -40) = -40; % Dynamic range limit
    
    % Plot azimuth pattern (phi = pi/2)
    figure(1);
    polarplot(theta, E_db(round(length(phi)/2), :), 'LineWidth', 2);
    title(sprintf('Azimuth Beam Pattern @ Near Field (r = %.2fλ)\n%d-Element Yagi Array', r/lambda, N));
    % rlim([-40 0]);
    set(gca, 'FontSize', 12);
    
    % Plot elevation pattern (theta = 0)
    figure(2);
    polarplot(phi, E_db(:, 90), 'LineWidth', 2);
    title(sprintf('Elevation Beam Pattern @ Near Field (r = %.2fλ)\n%d-Element Yagi Array', r/lambda, N));
    % rlim([-40 0]);
    set(gca, 'FontSize', 12);
    
    % 3D radiation pattern
    figure(3);
    [X, Y, Z] = sph2cart(Theta, Phi-pi/2, E_total);
    surf(X, Y, Z, E_db, 'EdgeColor', 'none');
    axis equal;
    colormap('jet');
    colorbar;
    title(sprintf('3D Beam Pattern @ Near Field (r = %.2fλ)\n%d-Element Yagi Array', r/lambda, N));
    xlabel('x (m)');
    ylabel('y (m)');
    zlabel('z (m)');
    set(gca, 'FontSize', 12);
    
    % Plot dipole positions
    figure(4);
    plot(z_pos, zeros(size(z_pos)), 'bo', 'MarkerSize', 10, 'MarkerFaceColor', 'b');
    hold on;
    plot(z_pos(2), 0, 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r'); % Driven element
    hold off;
    xlabel('Position along array axis (m)');
    ylabel('');
    title(sprintf('Dipole Element Positions\nDriven element at position 2 (%.3f m)', z_pos(2)));
    grid on;
    legend('Parasitic elements', 'Driven element', 'Location', 'best');
    set(gca, 'FontSize', 12);
    ylim([-0.1 0.1]);
    
    % Plot current distributions
    figure(5);
    colors = lines(N); % Different color for each element
    for n = 1:N
        L = L_elements(n);
        z_seg = linspace(-L/2, L/2, num_segments);
        
        if n == 2 % Driven element
            I_n = I(z_seg, L);
            plot(z_seg, abs(I_n), 'Color', colors(n,:), 'LineWidth', 3);
        else % Parasitic elements
            if n == 1 % Reflector
                I_n = 0.8 * abs(I(z_seg, L)) * exp(1j*pi/2);
            else % Directors
                I_n = 0.6 * abs(I(z_seg, L)) * exp(-1j*pi/4);
            end
            plot(z_seg, abs(I_n), 'Color', colors(n,:));
        end
        hold on;
    end
    hold off;
    xlabel('Position along dipole (m)');
    ylabel('Current magnitude (normalized)');
    title('Current Distributions on Dipole Elements');
    grid on;
    legend('Parasitic elements', 'Driven element', 'Location', 'best');
    set(gca, 'FontSize', 10);
    
    % Display element details in command window
    fprintf('\nElement details:\n');
    fprintf('%-10s %-12s %-10s %-15s %s\n', 'Element', 'Position(m)', 'Length(m)', 'Type', 'Spacing(m)');
    fprintf('%-10d %-12.4f %-10.4f %-15s %s\n', 1, z_pos(1), R1, 'Reflector', 'N/A');
    fprintf('%-10d %-12.4f %-10.4f %-15s %s\n', 2, z_pos(2), E1, 'Driven', num2str(R1s));
    for n = 3:N
        fprintf('%-10d %-12.4f %-10.4f %-15s %.4f\n', n, z_pos(n), D1(n-2), ...
            sprintf('Director %d', n-2), D2s(n-2));
    end
end
% function yagi_near_field_beam_pattern()
%     % Parameters
%     c = 299792458; % Speed of light (m/s)
% 
%     f0 = 450e6; % Reference resonant frequency (Hz)
%     lambda0 = c/f0; % Reference resonant wavelength (m) - for single dipole
% 
%     % Array parameters
%     N = 10; % Number of dipole elements
%     d = 0.25*lambda0; % Separation distance between elements (m)
%     L = 0.47*lambda0; % Length of each dipole (m) - typically slightly shorter than lambda/2
% 
%     % Frequency shift parameters (empirical)
%     freq_shift_factor = 0.98 - 0.005*(N-2); % Frequency shifts left with more elements
% 
%     % Adjusted resonant parameters
%     lambda_res = lambda0 * freq_shift_factor;
%     f_res = f0 / freq_shift_factor;
% 
%     fprintf('Resonant wavelength with %d elements: %.4f m (shifted by %.2f%%)\n', ...
%             N, lambda_res, (1-freq_shift_factor)*100);
% 
%     % Simulation parameters
%     theta = linspace(-pi, pi, 181); % Azimuth angles (rad)
%     phi = linspace(0, pi, 91); % Elevation angles (rad)
%     r = 2*N*d; % Observation distance (near field)
% 
%     % Create position vectors for dipoles (along x-axis)
%     % Driven element is at position 2 (index 2)
%     z_pos = (0:N-1)*d; % Elements spaced by d starting at 0
%     z_pos = z_pos - z_pos(2); % Position driven element (2nd) at 0
% 
%     % Calculate near-field pattern
%     [Theta, Phi] = meshgrid(theta, phi);
%     E_total = zeros(size(Theta));
% 
%     for n = 1:N
%         % Calculate relative phase
%         if n == 2
%             phase = 0; % Driven element
%             current = 1; % Normalized current
%         elseif n == 1
%             % Reflector (position 1, left of driven element)
%             phase = pi/2;
%             current = 0.8;
%         else
%             % Directors (positions 3 through N, right of driven element)
%             phase = -pi/4;
%             current = 0.6;
%         end
% 
%         % Calculate distance from each dipole to observation point
%         rn = sqrt(r^2 + z_pos(n)^2 - 2*r*z_pos(n)*sin(Theta).*cos(Phi));
% 
%         % Calculate field contribution from each dipole
%         % Simplified dipole pattern in near field
%         En = current * (cos(pi*L/lambda_res * cos(Theta)) - cos(pi*L/lambda_res)) ./ sin(Theta);
%         En(isnan(En)) = 0; % Handle division by zero
% 
%         % Add phase and propagation delay
%         k = 2*pi/lambda_res;
%         E_total = E_total + En .* exp(1i*(phase - k*rn)) ./ rn;
%     end
% 
%     % Normalize and plot
%     E_total = abs(E_total);
%     E_total = E_total/max(E_total(:)); % Normalize to maximum
% 
%     % Convert to dB
%     E_db = 10*log10(E_total);
%     E_db(E_db < -40) = -40; % Dynamic range limit
% 
%     % Plot azimuth pattern (phi = pi/2)
%     figure(1);
%     polarplot(theta, E_db(round(length(phi)/2), :), 'LineWidth', 2);
%     title(sprintf('Azimuth Beam Pattern @ Near Field (r = %.2fλ)\n%d-Element Yagi Array', r/lambda0, N));
%     rlim([-40 0]);
% 
%     % Plot elevation pattern (theta = 0)
%     figure(2);
%     polarplot(phi, E_db(:, round(length(theta)/2)), 'LineWidth', 2);
%     title(sprintf('Elevation Beam Pattern @ Near Field (r = %.2fλ)\n%d-Element Yagi Array', r/lambda0, N));
%     rlim([-40 0]);
% 
%     % 3D pattern
%     figure(3);
%     [X, Y, Z] = sph2cart(Theta, Phi-pi/2, E_total);
%     surf(X, Y, Z, E_db, 'EdgeColor', 'none');
%     axis equal;
%     colormap('jet');
%     colorbar;
%     title(sprintf('3D Beam Pattern @ Near Field (r = %.2fλ)\n%d-Element Yagi Array', r/lambda0, N));
%     xlabel('x');
%     ylabel('y');
%     zlabel('z');
% 
%     % Plot dipole positions
%     figure(4);
%     plot(z_pos, zeros(size(z_pos)), 'bo', 'MarkerSize', 10, 'MarkerFaceColor', 'b');
%     hold on;
%     plot(z_pos(2), 0, 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r'); % Highlight driven element
%     hold off;
%     xlabel('Position along array axis (m)');
%     title(sprintf('Dipole Element Positions\nDriven element at position 2 (%.2f m)', z_pos(2)));
%     grid on;
%     legend('Parasitic elements', 'Driven element', 'Location', 'best');
% 
%     % Display element positions
%     fprintf('\nElement positions:\n');
%     for n = 1:N
%         if n == 2
%             type = 'DRIVEN';
%         elseif n == 1
%             type = 'REFLECTOR';
%         else
%             type = 'DIRECTOR';
%         end
%         fprintf('Element %d: %6.2f m (%s)\n', n, z_pos(n), type);
%     end
% end