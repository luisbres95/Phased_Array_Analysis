function [Fmean,Fvec] = FWHM_calc(V1,El_ind_rot,El_Elec1,Az,El)
for j=1:length(Az)
        if El_Elec1 >=20
            ElrotBand=find(El >= 80 & El <= 90);
        elseif El_Elec1<20 || El_Elec1>10
            ElrotBand=find(El >= 60 & El <= 90);
        elseif El_Elec1<=10
            ElrotBand=find(El >= 30 & El <= 90);
        end
        MLrot(j) = V1(El_ind_rot, j);
        % Calculate FWHM
        half_max = 10*log10((10.^(MLrot(j)/10)/2));
        % Find the indices where the value is just above and below half_max
        above_half_max = find(V1(ElrotBand,j) >= half_max)';
        below_half_max=  find(V1(ElrotBand,j) <= half_max)';
        if ~isempty(above_half_max) || ~isempty(below_half_max)
            el_above = ElrotBand((above_half_max(1)));
        
        if ~isempty(below_half_max) && below_half_max(end) > 0
            el_below = ElrotBand(below_half_max(end));
        else
            el_below = NaN; % Handle the case where below_half_max is empty or invalid
        end
        
        if ~isnan(el_below)
            diff = (El(el_above) + El(el_below)) / 2;
            FWHM(j) = (90 - diff) * 2;
        else
            FWHM(j) = NaN; % Set FWHM to NaN if el_below is invalid
        end
        else
            FWHM(j) = NaN; % If no values are above half_max, set FWHM to NaN
        end
        Fvec=FWHM;
        Fmean=mean(FWHM);
end