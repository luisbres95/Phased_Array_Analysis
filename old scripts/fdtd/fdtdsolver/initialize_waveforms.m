disp('Initializing source waveforms');
% Initialize sinusoidal waveforms
if isfield(waveforms, 'sinusoidal')
    for ind = 1:size(waveforms.sinusoidal, 2)
        waveforms.sinusoidal(ind).waveform = sin(2 * pi * waveforms.sinusoidal(ind).frequency * time);
        waveforms.sinusoidal(ind).t0 = 0;
    end
end

% Initialize unit step waveforms
if isfield(waveforms, 'unitstep')
    for ind = 1:size(waveforms.unitstep, 2)
        start_index = waveforms.unitstep(ind).starttime_step;
        waveforms.unitstep(ind).waveform(1:number_of_time_steps) = 1;
        waveforms.unitstep(ind).waveform(1:start_index - 1) = 0;
        waveforms.unitstep(ind).t0 = 0;
    end
end

% Initialize Gaussian waveforms
if isfield(waveforms, 'gaussian')
    for ind = 1:size(waveforms.gaussian, 2)
        if waveforms.gaussian(ind).number_of_cells_per_wavelength == 0
            nc = number_of_cells_per_wavelength;
        else
            nc = waveforms.gaussian(ind).number_of_cells_per_wavelength;
        end
        waveforms.gaussian(ind).maximum_frequency = c / (nc * max([dx, dy, dz]));
        tau = (nc * max([dx, dy, dz])) / (2 * c);
        t0 = 4.5 * waveforms.gaussian(ind).tau;
        waveforms.gaussian(ind).t0 = t0;
        waveforms.gaussian(ind).waveform = exp(-((time - t0) / tau).^2);
    end
end

% Initialize derivative of Gaussian waveforms
if isfield(waveforms, 'derivative_gaussian')
    for ind = 1:size(waveforms.derivative_gaussian, 2)
        wfrm = waveforms.derivative_gaussian(ind);
        if wfrm.number_of_cells_per_wavelength == 0
            nc = number_of_cells_per_wavelength;
        else
            nc = waveforms.derivative_gaussian(ind).number_of_cells_per_wavelength;
        end
        waveforms.derivative_gaussian(ind).maximum_frequency = c / (nc * max([dx, dy, dz]));
        tau = (nc * max([dx, dy, dz])) / (2 * c);
        t0 = 4.5 * waveforms.derivative_gaussian(ind).tau;
        waveforms.derivative_gaussian(ind).t0 = t0;
        waveforms.derivative_gaussian(ind).waveform = -((sqrt(2 * exp(1)) / tau) * (time - t0)) .* exp(-((time - t0) / tau).^2);
    end
end

% Initialize cosine modulated Gaussian waveforms
if isfield(waveforms, 'cosine_modulated_gaussian')
    for ind = 1:size(waveforms.cosine_modulated_gaussian, 2)
        frequency = waveforms.cosine_modulated_gaussian(ind).modulation_frequency;
        tau = 0.966 / waveforms.cosine_modulated_gaussian(ind).bandwidth;
        t0 = 4.5 * waveforms.cosine_modulated_gaussian(ind).tau;
        waveforms.cosine_modulated_gaussian(ind).t0 = t0;
        waveforms.cosine_modulated_gaussian(ind).waveform = cos(2 * pi * frequency * (time - t0)) .* exp(-((time - t0) / tau).^2);
    end
end
