function  LeoPackPlotter(MLU,SLU,SLmaxU,SLmeanU,FWHM_U,skyGU,bwMnU,AzU,SLhpU,OmegaU,...
    MLV,SLV,SLmaxV,SLmeanV,FWHM_V,skyGV,bwMnV,AzV,SLhpV,OmegaV)
dAz=1; %azimuith array step
Az=-180:dAz:180; %azimuth array
% Create a tiled layout with two rows and one column
tiledlayout(2, 1, 'TileSpacing', 'none', 'Padding', 'none');

% Top plot
nexttile;
MLhp_U=10*log10(10.^(mean(MLU)/10)/2);
plot(Az,MLU,'r');
hold on
yline(MLhp_U,'-.r')
plot(Az,SLU,'b');
plot(AzU,SLmaxU,'r.','MarkerSize',12);
yline(SLmeanU);
yline(skyGU,"m")
ylabel('UHF Amplitude');
ylim([(min([skyGU,SLV,SLU,skyGV])-5) (max(MLU)+15)]);
xlim([min(Az) max(Az)]);
set(gca, 'XTickLabel', []); % Remove x-axis labels

legend({['ML: ',num2str(max(MLU),3),' dBi | BW_{HP}: ',num2str(mean(FWHM_U),3),'\circ | N_{SL>HP}: ',num2str(SLhpU),' peaks'],...
    ['ML_{HP}: ',num2str((MLhp_U),3), ' dBi | \Omega_{SL>HP}:',num2str(OmegaU,4),' sr'],...
    ['SL_{peak}(\phi) | \langle\Delta\theta_{SL}\rangle: ',num2str(bwMnU,3),'\circ'],...
    ['SL_{max}: ',num2str(SLmaxU,3),' dBi',' | A_{dBi}: ',num2str(max(MLU)-SLmaxU,3),' dBi'],... 
    ['\langleSL\rangle: ',num2str(SLmeanU,3),' dBi',' | A_{dBi}: ',num2str(max(MLU)-SLmeanU,3),' dBi'],...
    ['\langleBP(\theta,\phi)\rangle: ',num2str(mean(skyGU),3),' dBi']},'FontSize',9,'NumColumns',2);

grid;
hold off;
box on; 

% Bottom plot
nexttile;
MLhp_V=10*log10(10.^(mean(MLV)/10)/2);
plot(Az,MLV,'r');
hold on
yline(MLhp_V,'-.r')
plot(Az,SLV,'b');
plot(AzV,SLmaxV,'r.','MarkerSize',12);
yline(SLmeanV);
yline(skyGV,"m")
ylim([(min([skyGU,SLV,SLU,skyGV])-5) (max(MLU)+15)]);
xlim([min(Az) max(Az)]);

legend({['ML: ',num2str(max(MLV),3),' dBi | BW_{HP}: ',num2str(mean(FWHM_V),3),'\circ | N_{SL>HP}: ',num2str(SLhpV),' peaks'],...
    ['ML_{HP}: ',num2str((MLhp_U),3), ' dBi | \Omega_{SL>HP}:',num2str(OmegaV,4),' sr'],...
    ['SL_{peak}(\phi) | \langle\Delta\theta_{SL}\rangle: ',num2str(bwMnV,3),'\circ'],...
    ['SL_{max}: ',num2str(SLmaxV,3),' dBi',' | A_{dBi}: ',num2str(max(MLV)-SLmaxV,3),' dBi'],... 
    ['\langleSL\rangle: ',num2str(SLmeanV,3),' dBi',' | A_{dBi}: ',num2str(max(MLV)-SLmeanV,3),' dBi'],...
    ['\langleBP(\theta,\phi)\rangle: ',num2str(mean(skyGV),3),' dBi']},'FontSize',9,'NumColumns',2);

grid;
hold off;

ylabel('VHF Amplitude');
xlabel('Azimuth Angle [\circ]'); % Only show x-axis label for the bottom plot
box on; 

end
