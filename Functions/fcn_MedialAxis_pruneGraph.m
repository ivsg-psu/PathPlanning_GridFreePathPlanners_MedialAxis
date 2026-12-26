function [adjacency_matrix, triangle_chains, nodes] = fcn_MedialAxis_pruneGraph(adjacency_matrix, triangle_chains, nodes, xcc, ycc, shrunk_polytopes, flag_do_plot, options)
% fcn_MedialAxis_pruneGraph
%
% This trims the medial axis graph, as made by fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains,
% by removing through nodes (nodes that have fewer than 3 departing edges and thus are effectively
% not a decision point) and removing dead ends (edges that branch off from the graph and do not rec-
% onnect anywhere).  It does this in an iterative process until convergence occurs (the graph stops
% changing) because removing a through node can create a dead end and vice versa.  The user may wish
% to use this function to reduce graph size while still having an edge per gap between obstacles
% but the user may wish to skip using this function if having the graph cover a greater spatial ex-
% tent is desirable.
%
% FORMAT:
%
%       [adjacency_matrix, triangle_chains, nodes] = ...
%           fcn_MedialAxis_pruneGraph(...
%           adjacency_matrix, triangle_chains, nodes, xcc, ycc, ...
%           shrunk_polytopes, (FigNum=figNum))
%
% The older form, with a 1 or 0 by position after the last input for a plot or
% none (flag_do_plot), still works. It will be removed later.
%
% INPUTS:
%
%    Useful variables for inputs: N - number of nodes, M - number of edges, P_M - number of triangles
%       in the Mth edge, Q - number of triangles in the triangulation.
%
%    adjacency_matrix: Like the visibility graph but rather than indicating 2 nodes are visible,
%       it indicates 2 nodes are connected by an edge.
%       This an NxN matrix where N is the number of nodes in the map.
%       A 1 is in position i,j if node j is visible from point i.  0 otherwise.
%
%    triangle_chains: an Mx3 cell array with a row for each edge in the medial axis graph.  The first
%      column contains an int for the node ID for the start of the chain.  The second is the end node.
%      The third column is a 1xP_M array of integers representing IDs of the triangles whose circumcenters
%      form the "chain of triangles" connecting the two nodes. P_M can be different for each row, M.
%
%    nodes: a Nx1 array of integers.  The integers are the IDs of the triangles that are 3-connected,
%      i.e., their circumcenters are nodes in the medial axis graph.  The position in the nodes array
%      is the node ID and the value is the triangle ID.  E.g., if nodes(10)=146, then the 10th node
%      in the adjacency_matrix and triangle_chains struct is the 146th triangle in
%      the Delaunay triangulation.
%
%    xcc: Qx1 array of doubles.  The x positions of the circumcenters of the triangles.
%
%    ycc: Qx1 array of doubles.  The y positions of the circumcenters of the triangles.
%
%    shrunk_polytopes: the polytope struct array
%
%    (OPTIONAL INPUTS, given as Name=Value pairs)
%
%    FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%    Useful variables for outputs: N - number of nodes, M - number of edges, P_M - number of triangles
%       in the Mth edge, Q - number of triangles in the triangulation.
%
%    adjacency_matrix: same size as the input adjacency matrix but nodes that are no longer adjacent
%      due to pruning have their 1's set to 0's
%
%    triangle_chains: same size as input triangle_chains data structure but edges that have been
%      pruned have an empty third column (i.e., there is no chain of triangles between the nodes)
%
%    nodes: same size as input nodes array but nodes that have been removed due to pruning are set
%      to NaN
%
% DEPENDENCIES:
%
%    fcn_MedialAxis_removeDeadEnds
%    fcn_MedialAxis_removeThroughNodes
%    fcn_MedialAxis_plotGraph
%
% EXAMPLES:
%
%    See the script: script_test_fcn_MedialAxis_pruneGraph
%    for a full test suite. Documents/medial_axis_planning.pptx has a flow
%    chart of the planner.
%
% This function was written Spring 2024 by Steve Harnett
% Questions or comments? contact sjharnett@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2024, Spring by Steve Harnett
% - first write of function
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved from BoundedAStar to the MedialAxis repo
% - In the IVSG template's form: input checks by MATLAB's own functions, fast
%   % mode, and one plot, asked for with FigNum. Plot labels name no units
% - Prints nothing. The plot shows the graph after pruning, no longer every
%   % step of it
% - Fixed bug B005: on maps with one or two obstacles, all nodes were taken
%   % for dead ends, and nothing was left of the graph

% TO-DO:
%
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)

% Declare the inputs. This block only names the inputs and sets the option
% defaults. The real input checks are in the gated section below, which can be
% skipped with FigNum=-1 or with the MATLABFLAG_MEDIALAXIS_FLAG_CHECK_INPUTS
% environment variable.
arguments
    adjacency_matrix
    triangle_chains
    nodes
    xcc
    ycc
    shrunk_polytopes
    flag_do_plot = [] % by position, as in older code: 1 to plot, 0 not to
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end

% The older form: a 1 asks for a plot, in a new figure
if isequal(flag_do_plot,1) && isempty(options.FigNum)
    newFigure = figure;
    options.FigNum = newFigure.Number;
elseif ~isempty(flag_do_plot) && ~isequal(flag_do_plot,0) && ~isequal(flag_do_plot,1)
    error('MedialAxis:pruneGraph:badOption','flag_do_plot must be 1 or 0. Better: leave it out, and give FigNum.');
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
    debug_figNum = 999978; %#ok<NASGU>
else
    debug_figNum = []; %#ok<NASGU>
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
        fcn_INTERNAL_checkGraph(adjacency_matrix, triangle_chains, nodes, xcc, ycc);
        if ~isempty(shrunk_polytopes) && (~isstruct(shrunk_polytopes) || ~isfield(shrunk_polytopes,'vertices'))
            error('MedialAxis:pruneGraph:badPolytopes','shrunk_polytopes must be a structure array with the field vertices, or [].');
        end
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed) && ~isempty(options.FigNum)
    figNum = options.FigNum;
    flag_do_plots = 1;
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

% need to store previous state of triangle_chains struct to check for convergence
prev_triangle_chains = nan; % initialize the previous triangle_chains structure to nothing until we iterate the pruning once
% need to repeat the removal of through nodes and the pruning of dead ends until the triangle_chains structure stops changing
while ~isequal(triangle_chains,prev_triangle_chains)
    %% compute branching factor (connectivity)
    % branching factor is the number of nodes connected to each node
    branching_factor_outbound = sum(adjacency_matrix,2)-1; % number of destination nodes per node (excluding self)
    branching_factor_inbound = [sum(adjacency_matrix,1)-1]'; % number of departing nodes per node (excluding self)
    % need to compare the sum of the rows and the sum of the columns.
    % This will tell us inbound and outbound connections per node in an asymmetric graph
    % if a node has 2 in but 3 out we would want to treat it as 3-connected becuase it does serve that role in one direction
    % i.e. a nodes connectedness is determined by its max connectedness of max{in,out}
    max_branching_factor = max(branching_factor_inbound,branching_factor_outbound);
    % A node with one neighbor is a dead end only if one corridor leads there.
    % Around one or two obstacles, two nodes are joined only to each other, by
    % two or three corridors, and there is a choice between these
    is_kept_chain = ~cellfun(@isempty,triangle_chains(:,3));
    chains_out = sum([triangle_chains{is_kept_chain,1}]' == 1:length(nodes),1)';
    chains_in  = sum([triangle_chains{is_kept_chain,2}]' == 1:length(nodes),1)';
    corridors_per_node = max(chains_out,chains_in);
    dead_end_branching_factor = max_branching_factor;
    has_parallel_corridors = max_branching_factor==1 & corridors_per_node>1;
    dead_end_branching_factor(has_parallel_corridors) = corridors_per_node(has_parallel_corridors);
    %% remove through-put nodes
    prev_triangle_chains = triangle_chains; % store the current triangle chain structure before we modify it
    [adjacency_matrix, triangle_chains, nodes] = fcn_MedialAxis_removeThroughNodes(adjacency_matrix, triangle_chains, nodes, max_branching_factor, FigNum=-1);
    % TODO @sjharnett do we want to set these to zero/empty or actually remove them? Removing would require re-indexing
    %% remove dead ends
    [adjacency_matrix, triangle_chains, nodes] = fcn_MedialAxis_removeDeadEnds(adjacency_matrix, triangle_chains, nodes, dead_end_branching_factor, FigNum=-1);
end % end outer while loop that loops until convergence occurs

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
if flag_do_plots

    axesHandle = fcn_MedialAxis_plotGraph(triangle_chains, nodes, xcc, ycc, Polytopes=shrunk_polytopes, FigNum=figNum);
    title(axesHandle,'Medial axis graph after pruning');
end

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

%% fcn_INTERNAL_checkGraph
function fcn_INTERNAL_checkGraph(adjacency_matrix, triangle_chains, nodes, xcc, ycc)
% Stops with an error if the parts of a medial axis graph do not fit together
numNodes = numel(nodes);
if ~(isnumeric(adjacency_matrix) || islogical(adjacency_matrix)) || ~isequal(size(adjacency_matrix),[numNodes numNodes])
    error('MedialAxis:pruneGraph:badGraph','adjacency_matrix must be square, with one row per entry of nodes.');
end
if ~iscell(triangle_chains) || size(triangle_chains,2)<3
    error('MedialAxis:pruneGraph:badGraph','triangle_chains must be a cell array of at least 3 columns.');
end
if ~isnumeric(xcc) || ~isnumeric(ycc) || numel(xcc)~=numel(ycc)
    error('MedialAxis:pruneGraph:badGraph','xcc and ycc must be numbers, one of each per triangle.');
end
end % Ends fcn_INTERNAL_checkGraph
