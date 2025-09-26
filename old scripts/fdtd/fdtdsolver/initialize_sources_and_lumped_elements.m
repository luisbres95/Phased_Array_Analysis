disp('initializing sources and lumped element components');
number_of_voltage_sources = size(voltage_sources, 2);
number_of_current_sources = size(current_sources, 2);
number_of_resistors = size(resistors, 2);
number_of_inductors = size(inductors, 2);
number_of_capacitors = size(capacitors, 2);
number_of_diodes = size(diodes, 2);

% initialize waveforms
initialize_waveforms;

% voltage sources
for ind = 1:number_of_voltage_sources
    is = round((voltage_sources(ind).min_x - fdtd_domain.min_x) / dx) + 1;
    js = round((voltage_sources(ind).min_y - fdtd_domain.min_y) / dy) + 1;
    ks = round((voltage_sources(ind).min_z - fdtd_domain.min_z) / dz) + 1;
    ie = round((voltage_sources(ind).max_x - fdtd_domain.min_x) / dx) + 1;
    je = round((voltage_sources(ind).max_y - fdtd_domain.min_y) / dy) + 1;
    ke = round((voltage_sources(ind).max_z - fdtd_domain.min_z) / dz) + 1;
    
    voltage_sources(ind).is = is;
    voltage_sources(ind).js = js;
    voltage_sources(ind).ks = ks;
    voltage_sources(ind).ie = ie;
    voltage_sources(ind).je = je;
    voltage_sources(ind).ke = ke;
    
    switch voltage_sources(ind).direction(1)
        case 'x'
            n_fields = ie - is;
            r_magnitude_factor = (1 + je - js) * (1 + ke - ks) / (ie - is);
        case 'y'
            n_fields = je - js;
            r_magnitude_factor = (1 + ie - is) * (1 + ke - ks) / (je - js);
        case 'z'
            n_fields = ke - ks;
            r_magnitude_factor = (1 + ie - is) * (1 + je - js) / (ke - ks);
    end
    
    if strcmp(voltage_sources(ind).direction(2), 'n')
        v_magnitude_factor = -1 * voltage_sources(ind).magnitude / n_fields;
    else
        v_magnitude_factor = 1 * voltage_sources(ind).magnitude / n_fields;
    end
    
    voltage_sources(ind).resistance_per_component = r_magnitude_factor * voltage_sources(ind).resistance;
    
    % copy waveform of the waveform type to waveform of the source
    w_t_str = voltage_sources(ind).waveform_type;
    w_i_str = num2str(voltage_sources(ind).waveform_index);
    eval_str = ['a_waveform = waveforms.' w_t_str '(' w_i_str ').waveform;'];
    eval(eval_str);
    voltage_sources(ind).voltage_per_field = v_magnitude_factor * a_waveform;
    voltage_sources(ind).waveform = v_magnitude_factor * a_waveform * n_fields;
end

% current sources
for ind = 1:number_of_current_sources
    % similar initialization process for current sources
    % implementation skipped for brevity
end

% resistors
for ind = 1:number_of_resistors
    % similar initialization process for resistors
    % implementation skipped for brevity
end

% inductors
for ind = 1:number_of_inductors
    % similar initialization process for inductors
    % implementation skipped for brevity
end

% capacitors
for ind = 1:number_of_capacitors
    % similar initialization process for capacitors
    % implementation skipped for brevity
end

sigma_pec = material_types(material_type_index_pec).sigma_e;
% diodes
for ind = 1:number_of_diodes
    % similar initialization process for diodes
    % implementation skipped for brevity
end
