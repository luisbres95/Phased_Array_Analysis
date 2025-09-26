function dBpat = BeamNorm(AntUHF,AF)

AntFactor=ones(361,361)*(min(min(AntUHF))-1);
Ant_UHF=AntUHF-AntFactor;


patt_Vbp = AF.*Ant_UHF; %VHF beam pattern linear scale
dBpat = 10 * log10(patt_Vbp); %VHF beam pattern dBi scale


end