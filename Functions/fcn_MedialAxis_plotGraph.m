function axesHandle = fcn_MedialAxis_plotGraph(triangle_chains, nodes, xcc, ycc, options)
% fcn_MedialAxis_plotGraph
% Plots a medial axis graph: the corridors' center lines, and the nodes where
% they meet, over the obstacles if these are given. The planner's functions
% all draw their graph with it, so the graph always looks the same.
%
% FORMAT:
%
%       axesHandle = fcn_MedialAxis_plotGraph(triangle_chains, nodes, xcc, ycc, ...
%           (Polytopes=polytopes), (ColorBy=colorBy), (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      inputs, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      triangle_chains: an M x 3 or M x 5 cell array with a row for each
%      corridor: the numbers of its first and last node, and the triangles
%      whose circumcenters make up its center line, in order. Columns 4 and 5,
%      if there, are its width and its length. A corridor that was removed has
%      an empty column 3, and is not drawn.
%
%      nodes: a vector with the triangle of each node, NaN for a node that was
%      removed. Use [] to draw no nodes.
%
%      xcc, ycc: vectors with the circumcenter of each triangle
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      Polytopes: a structure array with the field vertices: the room first,
%      drawn as an outline, then the obstacles, filled. Default is [], for
%      none.
%
%      ColorBy: 'none' for one color (the default), 'width' or 'length' to
%      color each corridor by column 4 or 5 of triangle_chains, with a color
%      bar.
%
%      FigNum: a figure number to plot into. Default is [], for a new figure.
%      If set to -1, nothing is plotted, and axesHandle is empty.
%
% OUTPUTS:
%
%      axesHandle: the axes that hold the plot, with "hold on", so more can be
%      added
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_MedialAxis_plotGraph for a full test suite.
%
% This function was written on 2026_12_26 by S. Brennan (drafted with Claude),
% from the plots that S. Harnett made in the planner's functions
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - wrote the code, so that one function draws the graph for all others

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. This block only names the inputs and sets the option
% defaults. The real input checks are in the gated section below, which can be
% skipped with the MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS environment variable.
arguments
    triangle_chains
    nodes
    xcc
    ycc
    options.Polytopes = []   % the room, then the obstacles
    options.ColorBy = 'none' % 'none', 'width' or 'length'
    options.FigNum = []      % Figure to plot into; [] for a new one, -1 for no plot
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS");
    MATLABFLAG_MEDIALAXIS_FLAG_DO_DEBUG = getenv("MATLABFLAG_MEDIALAXIS_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_MEDIALAXIS_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_MEDIALAXIS_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS);
    end
end

% flag_do_debug = 1;

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 0==flag_max_speed
    if flag_check_inputs
        if ~iscell(triangle_chains) || size(triangle_chains,2)<3
            error('MedialAxis:plotGraph:badGraph','triangle_chains must be a cell array of at least 3 columns.');
        end
        if ~isnumeric(xcc) || ~isnumeric(ycc) || numel(xcc)~=numel(ycc)
            error('MedialAxis:plotGraph:badGraph','xcc and ycc must be numbers, one of each per triangle.');
        end
        if ~isempty(options.Polytopes) && (~isstruct(options.Polytopes) || ~isfield(options.Polytopes,'vertices'))
            error('MedialAxis:plotGraph:badPolytopes','The Polytopes option must be a structure array with the field vertices, or [].');
        end
        if ~any(strcmp(options.ColorBy,{'none','width','length'}))
            error('MedialAxis:plotGraph:badOption','The ColorBy option must be ''none'', ''width'' or ''length''.');
        end
        if ~strcmp(options.ColorBy,'none') && size(triangle_chains,2)<5
            error('MedialAxis:plotGraph:badOption','To color by width or length, triangle_chains needs its columns 4 and 5.');
        end
    end
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

axesHandle = [];
if 0==flag_max_speed

    % Prep the figure. Every plotting call below is given the figure or axes
    % handle, so nothing can land in another figure
    if isempty(options.FigNum)
        figHandle = figure;
    else
        figHandle = figure(options.FigNum);
    end
    clf(figHandle);
    axesHandle = axes('Parent',figHandle);
    hold(axesHandle,'on');
    box(axesHandle,'on');
    axis(axesHandle,'equal');
    xlabel(axesHandle,'x');
    ylabel(axesHandle,'y');

    % The obstacles are one plotted object each, but one line in the legend
    for ith_polytope = 1:numel(options.Polytopes)
        corners = options.Polytopes(ith_polytope).vertices;
        if ith_polytope==1
            plot(axesHandle,corners(:,1),corners(:,2),'k-','LineWidth',1.5,'DisplayName','The room');
        else
            obstacleHandle = fill(axesHandle,corners(:,1),corners(:,2),[0.75 0.75 1],'EdgeColor',[0.3 0.3 0.8],'DisplayName','Obstacles');
            if ith_polytope>2
                set(obstacleHandle,'HandleVisibility','off');
            end
        end
    end

    % The corridors
    isKept = ~cellfun(@isempty,triangle_chains(:,3));
    keptChains = triangle_chains(isKept,:);
    if strcmp(options.ColorBy,'none')
        % All in one line, with a NaN between corridors to lift the pen
        linePoints = cellfun(@(chain) [reshape(xcc(chain),[],1) reshape(ycc(chain),[],1); NaN NaN],keptChains(:,3),'UniformOutput',false);
        linePoints = vertcat(linePoints{:},[NaN NaN]);
        plot(axesHandle,linePoints(:,1),linePoints(:,2),'-','Color',[0.85 0.33 0.1],'LineWidth',1.5,'DisplayName','Middle of the corridors');
    elseif ~isempty(keptChains)
        if strcmp(options.ColorBy,'width')
            values = [keptChains{:,4}];
        else
            values = [keptChains{:,5}];
        end
        colorList = turbo(256);
        colormap(axesHandle,colorList);
        lowValue = min(values);
        highValue = max(max(values),lowValue+eps(lowValue)); % one value only: no zero-size range
        for ith_chain = 1:size(keptChains,1)
            chain = keptChains{ith_chain,3};
            colorRow = 1+round(255*(values(ith_chain)-lowValue)/(highValue-lowValue));
            plot(axesHandle,xcc(chain),ycc(chain),'-','Color',colorList(colorRow,:),'LineWidth',2.5,'HandleVisibility','off');
        end
        clim(axesHandle,[lowValue highValue]);
        barHandle = colorbar(axesHandle);
        ylabel(barHandle,['corridor ' options.ColorBy]);
    end

    % The nodes that are still in the graph
    keptNodes = nodes(~isnan(nodes));
    if ~isempty(keptNodes)
        plot(axesHandle,xcc(keptNodes),ycc(keptNodes),'k.','MarkerSize',18,'DisplayName','Where corridors meet');
    end

    title(axesHandle,'Medial axis graph');
    legend(axesHandle,'Interpreter','none','Location','eastoutside');
end

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% (nothing here: plotting is this function's main code)

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% (none)
