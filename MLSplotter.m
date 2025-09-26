function MLS_plot = MLSplotter(AF,NewAnt,y,Az_Elec,El_Elec,plotFlag)


dAz=1; %azimuith array step
dEl=0.5; %elevation array step
Az=-180:dAz:180; %azimuth array
El=-90:dEl:90; %elevation array

patt_Vbp = AF.*NewAnt; %beam pattern linear scale
Vbp = 10 * log10(patt_Vbp); %beam pattern dBi scale
MLS_data = MSL_extractor(Vbp,Az_Elec,El_Elec,Az,El,y);

MainLobeU=MLS_data.MainLobe;
SideLobeU=MLS_data.SideLobe;
ind=MLS_data.ind;
bw=MLS_data.bw;
FWHM_s=MLS_data.FWHM;
skyG=MLS_data.skyG;

bwmean=mean(bw);
FWHM=mean(FWHM_s);
SLmeanU=10*log10(mean(10.^(SideLobeU/10)));%UHF side lobe mean [dBi]
[maxslU,indiU]=max(SideLobeU); %UHF maximum side lobe
AzindSU=Az(indiU); %UHF Azimuth angle of max side lobe
SLsolid= SLhalfpower(Vbp,Az,Az_Elec,El,El_Elec,y);
SLhp=SLsolid.SLhp_sum;
OmegaSL=sum(SLsolid.Omega_sidelobe);


MLC_avg_dB=SLsolid.MLC_avg_dB;


if strcmpi(plotFlag, 'YES')
    MLhp = 10 * log10(10.^(mean(MainLobeU)/10) / 2);
    % ax = gca; % Get current axes handle
    plot(Az, MainLobeU, 'r');
    hold on;
    yline(MLhp, '-.r');
    plot(Az, SideLobeU, 'b');
    plot(AzindSU, maxslU, 'r.', 'MarkerSize', 12);
    yline(SLmeanU);
    yline(MLC_avg_dB, "m");
    ylabel('Amplitude [dBi]');
    xlim([min(Az), max(Az)]);
    xlabel('Azimuthal Angle [\circ]');
    allY = [MainLobeU(:); SideLobeU(:); MLhp; maxslU; SLmeanU; MLC_avg_dB];
    ymin = min(allY); 
    ymax = max(allY);
    ylim([ymin-3 ymax+15])
    
    legend({['ML: ', num2str(max(MainLobeU), 3), ' dBi | BW_{HP}: ', num2str(mean(FWHM), 3), '\circ |  N_{SL>HP}: ',num2str(SLhp),' peaks'],...
        ['ML_{HP}: ', num2str((MLhp), 3), ' dBi | \Omega_{SL>HP}:',num2str(OmegaSL,4),' sr'],...
        ['SL_{peak}(\phi) | \langle\Delta\theta_{SL}\rangle: ', num2str(bwmean, 3), '\circ'],...
        ['SL_{max}: ', num2str(maxslU, 3), ' dBi', ' | A_{dBi}: ', num2str(max(MainLobeU) - maxslU, 3), ' dBi'],... 
        ['\langleSL\rangle: ', num2str(SLmeanU, 3), ' dBi', ' | A_{dBi}: ', num2str(max(MainLobeU) - SLmeanU, 3), ' dBi'],...
        ['MLC ratio: ', num2str(mean(MLC_avg_dB), 3), ' dBi']}, 'FontSize', 10,...
        'NumColumns',2);
   
% langleBP(\theta,\phi)\rangle
    

    grid;
    hold off;
end
MLS_plot.Vbp=Vbp;
MLS_plot.MainLobe=MLS_data.MainLobe;
MLS_plot.SideLobe=MLS_data.SideLobe;
MLS_plot.indSL=MLS_data.ind;
MLS_plot.maxsl=maxslU;
MLS_plot.SLmean=SLmeanU;
MLS_plot.FWHM=FWHM;
MLS_plot.skyG=MLC_avg_dB;
MLS_plot.bwmean=bwmean;
MLS_plot.AzindS=AzindSU;
MLS_plot.SLhp=SLhp;
MLS_plot.OmegaSL=OmegaSL;



end




