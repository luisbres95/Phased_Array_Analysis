% Figures for S-parameters
for ind = 1:number_of_ports
    if ports(ind).is_source_port == true
        frequencies = ports(ind).frequencies * 1e-9;
        for oind = 1:number_of_ports
            S = ports(ind).S(oind).values;
            Sdb = 20 * log10(abs(S));
            Sphase = angle(S) * 180 / pi;
            figure;
            subplot(2, 1, 1);
            plot(frequencies, Sdb, 'b-', 'linewidth', 1.5);
            title(['S', num2str(oind), num2str(ind)], 'fontsize', 12);
            xlabel('frequency (GHz)', 'fontsize', 12);
            ylabel('magnitude (dB)', 'fontsize', 12);
            grid on;
            subplot(2, 1, 2);
            plot(frequencies, Sphase, 'r-', 'linewidth', 1.5);
            xlabel('frequency (GHz)', 'fontsize', 12);
            ylabel('phase (degrees)', 'fontsize', 12);
            grid on;
            drawnow;
        end
    end
end
