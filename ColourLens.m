function ColourLens
% ColourLens: sample selection and deficiency changes update automatically.
base = fileparts(mfilename('fullpath'));
bg = [0.035 0.11 0.17]; panel = [0.075 0.19 0.26];
accent = [0 0.65 0.83]; white = [1 1 1]; muted = [0.65 0.77 0.83];
fontName = 'Poppins'; % Requires Poppins to be available in MATLAB Online/browser environment
fig = uifigure('Name','ColourLens - Color Vision Accessibility', ...
    'Position',[50 30 1300 850],'Color',bg);
main = uigridlayout(fig,[7 1]);
main.RowHeight = {75,105,115,'1x',75,48,22};
main.Padding = [20 15 20 10]; main.RowSpacing = 10; main.BackgroundColor = bg;
head = uipanel(main,'BackgroundColor',bg,'BorderType','none');
h = uigridlayout(head,[2 1]); h.RowHeight = {42,22}; h.BackgroundColor = bg; h.Padding = [5 0 0 0];
lab(h,'COLOURLENS',30,white,'bold'); lab(h,'COLOR VISION ACCESSIBILITY TOOL',11,muted,'normal');
settings = uipanel(main,'Title','IMAGE & SIMULATION SETTINGS','FontWeight','bold', ...
    'ForegroundColor',white,'BackgroundColor',panel);
g = uigridlayout(settings,[2 3]); g.RowHeight = {22,38}; g.ColumnWidth = {'1x','1x',220};
g.BackgroundColor = panel; g.Padding = [15 5 15 8];
lab(g,'SAMPLE IMAGE',11,muted,'bold'); lab(g,'COLOR BLINDNESS TYPE',11,muted,'bold');
lab(g,'CUSTOM IMAGE',11,muted,'bold');
sample = uidropdown(g,'Items',{'Flower','City'},'ItemsData',{'flower.jpg','city.jpg'}, ...
    'Value','flower.jpg','FontSize',14,'FontName',fontName);
type = uidropdown(g,'Items',{'Protanopia','Deuteranopia','Tritanopia'}, ...
    'Value','Deuteranopia','FontSize',14,'FontName',fontName);
uibutton(g,'Text','Upload Custom Image','BackgroundColor',accent,'FontColor',white, ...
    'FontName',fontName,'FontSize',13, ...
    'ButtonPushedFcn',@uploadImage);

% Short explanation of the selected color-vision deficiency
explainPanel = uipanel(main,'Title','ABOUT THIS EFFECT','FontWeight','bold', ...
    'ForegroundColor',white,'BackgroundColor',panel,'BorderType','none');
explainGrid = uigridlayout(explainPanel,[2 1]);
explainGrid.RowHeight = {25,'1x'};
explainGrid.Padding = [14 5 14 8];
explainGrid.RowSpacing = 5;
explainGrid.BackgroundColor = panel;

effectTitle = lab(explainGrid,'DEUTERANOPIA',13,accent,'bold');

effectDescription = lab(explainGrid, ...
    'Reduced or absent green-sensitive cone function. This can make it difficult to distinguish some reds and greens.', ...
    13,white,'normal');

effectDescription.WordWrap = 'on';
effectDescription.VerticalAlignment = 'top';
effectDescription.HorizontalAlignment = 'left';

comp = uigridlayout(main,[1 3]); comp.BackgroundColor = bg; comp.Padding = [0 0 0 0];
names = {'01  ORIGINAL IMAGE','02  SIMULATED VISION','03  DALTONIZED IMAGE'};
ax = gobjects(1,3);
for k=1:3
    p = uipanel(comp,'BackgroundColor',panel,'BorderType','none');
    q = uigridlayout(p,[2 1]); q.RowHeight = {35,'1x'}; q.BackgroundColor = panel;
    t = lab(q,names{k},13,white,'bold'); t.HorizontalAlignment = 'center';
    ax(k) = uiaxes(q); ax(k).Color = bg; ax(k).XTick = []; ax(k).YTick = [];
    ax(k).FontName = fontName;
end
info = uipanel(main,'BackgroundColor',panel,'BorderType','none');
i = uigridlayout(info,[2 2]); i.RowHeight = {25,25}; i.ColumnWidth = {'1x','1x'}; i.BackgroundColor = panel;
scoreLabel = lab(i,'Contrast preservation: --',18,accent,'bold');
status = lab(i,'Ready',13,[0.35 0.88 0.65],'bold');
imageInfo = lab(i,'Waiting for image',12,white,'normal');
resolution = lab(i,'Resolution: --',12,muted,'normal');
a = uigridlayout(main,[1 3]); a.BackgroundColor = bg; a.Padding = [0 0 0 0];
uibutton(a,'Text','Reset','FontName',fontName,'FontSize',13,'ButtonPushedFcn',@resetApp);
uibutton(a,'Text','Save Simulation','FontName',fontName,'FontSize',13,'ButtonPushedFcn',@(~,~)saveOutput(1));
uibutton(a,'Text','Save Corrected Image','BackgroundColor',accent,'FontColor',white, ...
    'FontName',fontName,'FontSize',13, ...
    'ButtonPushedFcn',@(~,~)saveOutput(2));
f = lab(main,'COLOURLENS | Digital Image Processing Project',11,muted,'normal'); f.HorizontalAlignment = 'center';
img = []; sim = []; corrected = []; currentName = '';
sample.ValueChangedFcn = @loadSample;
type.ValueChangedFcn = @changeType;
updateEffectDescription();
loadSample();

    function loadSample(~,~)
        filename = sample.Value;
        path = fullfile(base,'samples',filename);
        if ~isfile(path), path = fullfile(base,filename); end
        if ~isfile(path)
            uialert(fig,['Cannot find ' filename '. Upload it to the samples folder or beside ColourLens.m.'],'Missing image');
            return;
        end
        try
            [newImg,map] = imread(path);
            if ~isempty(map), newImg = ind2rgb(newImg,map); end
            img = newImg; currentName = filename; updateImage();
        catch ME
            uialert(fig,ME.message,'Image loading error');
        end
    end
    function uploadImage(~,~)
        [filename,path] = uigetfile({'*.jpg;*.jpeg;*.png;*.bmp;*.tif;*.tiff','Image files'},'Select an image');
        if isequal(filename,0), return; end
        try
            [newImg,map] = imread(fullfile(path,filename));
            if ~isempty(map), newImg = ind2rgb(newImg,map); end
            img = newImg; currentName = filename; updateImage();
        catch ME
            uialert(fig,ME.message,'Image loading error');
        end
    end
    function changeType(~,~)
        updateEffectDescription();
        if ~isempty(img), updateImage(); end
    end
    function updateEffectDescription()
        % Plain-language descriptions shown whenever the effect changes.
        switch lower(type.Value)
            case 'protanopia'
                effectTitle.Text = 'PROTANOPIA';
                effectDescription.Text = ['Protanopia is a type of red-green color blindness where the long-wavelength (L) cones are absent. People with protanopia cannot ' ...
                    'perceive red light and often confuse reds with greens, browns, and dark shades.' ...
                    'Prevalence: ~1.3% of males'];
            case 'deuteranopia'
                effectTitle.Text = 'DEUTERANOPIA';
                effectDescription.Text = ['Deuteranopia is the most common form of color blindness. The medium-wavelength (M) cones are missing, making it hard to ' ...
                    'distinguish between red and green hues. It affects daily tasks like reading traffic lights and choosing ripe fruit.' ...
                    'Prevalence: ~1.2% of males'];
            case 'tritanopia'
                effectTitle.Text = 'TRITANOPIA';
                effectDescription.Text = ['Tritanopia is a rare form of color blindness where the short-wavelength (S) cones are absent. Blues appear greenish, and yellows ' ...
                    'appear violet or light grey. It affects both males and females equally.' ...
                    'Prevalence: ~0.01% of population'];
        end
    end
    function updateImage()
        if isempty(img), return; end
        try
            status.Text = 'Processing...'; drawnow;
            [newSim,newCorrected,score] = colourlens_process(img,type.Value);
            imshow(img,'Parent',ax(1)); imshow(newSim,'Parent',ax(2));
            imshow(newCorrected,'Parent',ax(3));
            sim = newSim; corrected = newCorrected;
            scoreLabel.Text = sprintf('Contrast preservation: %.1f%%',score);
            imageInfo.Text = sprintf('Image: %s | %s',currentName,type.Value);
            resolution.Text = sprintf('Resolution: %d x %d pixels',size(img,2),size(img,1));
            status.Text = 'Processed successfully'; status.FontColor = [0.35 0.88 0.65];
            drawnow;
        catch ME
            sim = []; corrected = []; scoreLabel.Text = 'Contrast preservation: --';
            status.Text = 'Processing failed'; status.FontColor = [1 0.4 0.4];
            uialert(fig,ME.message,'Processing error');
        end
    end
    function saveOutput(which)
        if isempty(sim), uialert(fig,'Load and process an image first.','No output'); return; end
        if which==1, out=sim; default='simulation.png'; else, out=corrected; default='corrected.png'; end
        [filename,path] = uiputfile('*.png','Save image',default);
        if isequal(filename,0), return; end
        imwrite(out,fullfile(path,filename)); status.Text = 'Image saved successfully';
    end
    function resetApp(~,~)
        sample.Value = 'flower.jpg'; type.Value = 'Deuteranopia'; loadSample();
    end
end
function t = lab(parent,txt,sz,color,weight)
t = uilabel(parent,'Text',txt,'FontSize',sz,'FontColor',color, ...
    'FontWeight',weight,'FontName','Poppins');
end
