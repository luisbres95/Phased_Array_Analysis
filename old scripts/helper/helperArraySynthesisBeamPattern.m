function [azpat,elpat] = helperArraySynthesisBeamPattern(pos,angspan,w)
% This function helperArraySynthesisBeamPattern is only in support of
% ArraySynthesisExample. It may be removed in a future release.

%   Copyright 2013 The MathWorks, Inc.

if strcmpi(computer('arch'),'win32')
    % need to block processing due to memory limitatio in win32
    azpat = zeros(numel(angspan),size(w,3));
    elpat = azpat;
    
    for m = 1:20
        pageidx = (m-1)*10+1:m*10;
        wtemp = w(:,:,pageidx);
        wc = reshape([fliplr(wtemp) wtemp;rot90(wtemp,2) flipud(wtemp)],...
            [],size(wtemp,3));

        % azpat and elpat are NumAngles x blocksize
        azpat(:,pageidx) = mag2db(abs(squeeze(...
            sum(bsxfun(@times,steervec(pos,...
            [angspan;zeros(1,numel(angspan))]),permute(wc,[1 3 2])),1))));
        elpat(:,pageidx) = mag2db(abs(squeeze(...
            sum(bsxfun(@times,steervec(pos,...
            [zeros(1,numel(angspan));angspan]),permute(wc,[1 3 2])),1))));
    end

else
    % wc is NumElements x NumGenes
    wc = reshape([fliplr(w) w;rot90(w,2) flipud(w)],[],size(w,3));

    % azpat and elpat are NumAngles x NumGenes
    azpat = mag2db(abs(squeeze(sum(bsxfun(@times,steervec(pos,...
        [angspan;zeros(1,numel(angspan))]),permute(wc,[1 3 2])),1))));
    elpat = mag2db(abs(squeeze(sum(bsxfun(@times,steervec(pos,...
        [zeros(1,numel(angspan));angspan]),permute(wc,[1 3 2])),1))));

end

azpat = bsxfun(@minus,azpat,max(azpat));
elpat = bsxfun(@minus,elpat,max(elpat));
