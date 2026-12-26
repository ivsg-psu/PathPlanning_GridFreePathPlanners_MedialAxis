function [adjacency_matrix, triangle_chains, nodes] = fcn_MedialAxis_removeThroughNodes(adjacency_matrix, triangle_chains, nodes, max_branching_factor, flag_do_plot, options)
% fcn_MedialAxis_removeThroughNodes
%
% This trims the medial axis graph, as made by fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains,
% by removing through nodes (nodes that have fewer than 3 departing edges and thus are effectively
% not a decision point for the planner)
% This can be used by itself but is also wrapped by fcn_MedialAxis_pruneGraph.
%
% FORMAT:
%
%       [adjacency_matrix, triangle_chains, nodes] = ...
%           fcn_MedialAxis_removeThroughNodes(...
%           adjacency_matrix, triangle_chains, nodes, ...
%           max_branching_factor, (FigNum=figNum))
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
%    max_branching_factor: a Nx1 array of integers.
%      branching factor is the number of nodes connected to each node. An asymm-
%      etric graph can have a different number of nodes connected by outbound edges and nodes conne-
%      cted by inbound edges so this is the maximum of these two numbers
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
%    (none outside base MATLAB)
%
% EXAMPLES:
%
%    See the script: script_test_fcn_MedialAxis_removeThroughNodes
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
% -- first write of function
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved from BoundedAStar to the MedialAxis repo
% - In the IVSG template's form: input checks by MATLAB's own functions, fast
%   % mode, and one plot, asked for with FigNum. Plot labels name no units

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
    max_branching_factor
    flag_do_plot = [] % by position, as in older code: 1 to plot, 0 not to
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end

% The older form: a 1 asks for a plot, in a new figure
if isequal(flag_do_plot,1) && isempty(options.FigNum)
    newFigure = figure;
    options.FigNum = newFigure.Number;
elseif ~isempty(flag_do_plot) && ~isequal(flag_do_plot,0) && ~isequal(flag_do_plot,1)
    error('MedialAxis:removeThroughNodes:badOption','flag_do_plot must be 1 or 0. Better: leave it out, and give FigNum.');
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
        if ~iscell(triangle_chains) || size(triangle_chains,2)<3 || size(adjacency_matrix,1)~=numel(nodes) || numel(max_branching_factor)~=numel(nodes)
            error('MedialAxis:removeThroughNodes:badGraph','adjacency_matrix, nodes and max_branching_factor must describe the same nodes, and triangle_chains must be a cell array of at least 3 columns.');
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

idx_2_connected_nodes = find(max_branching_factor == 2); % all two connected nodes are through nodes
false_through_nodes = [];
% a false through node has 2 possible destinations but more than 1 possible path to at least one of these destinations
% it proved difficult to iterate over nodes with 2 connected triangle chains directly
% so instead we iterate over nodes with 2 possible destinations and
% allowlist the subset of these nodes with 2 possible destinations but more than 2 triangle chains
% these are the so-called false through nodes that must be excluded from the through nodes that will be removed
while ~isempty(idx_2_connected_nodes)
    % for each through node, t...
    t = idx_2_connected_nodes(1);
    adjacent_to_t = adjacency_matrix(t,:); % find t's adjacent nodes
    adjacent_to_t(t) = 0; % don't need self adjacency for this
    % find the node on either side...call these d and b
    d_and_b = find(adjacent_to_t==1);
    d = d_and_b(1);
    b = d_and_b(2);
    % need to find triangle chains for d to t and t to b...
    idx_chain_dt = find([triangle_chains{:,1}]'== d & [triangle_chains{:,2}]'== t);
    idx_chain_tb = find([triangle_chains{:,1}]'== t & [triangle_chains{:,2}]'== b);
    chain_dt = triangle_chains{idx_chain_dt,3};
    chain_tb = triangle_chains{idx_chain_tb,3};
    % do this again for reverse direction
    idx_chain_bt = find([triangle_chains{:,1}]'== b & [triangle_chains{:,2}]'== t);
    idx_chain_td = find([triangle_chains{:,1}]'== t & [triangle_chains{:,2}]'== d);
    chain_bt = triangle_chains{idx_chain_bt,3};
    chain_td = triangle_chains{idx_chain_td,3};
    % need to check for a false through node (a node with two possible destinations but more than two possible paths)
    if (length(idx_chain_dt) > 1 | length(idx_chain_tb) > 1 | length(idx_chain_bt) > 1 | length(idx_chain_td) > 1)
        false_through_nodes = [false_through_nodes, t]; % false through nodes get added to a list so we can track them
        % re-compute branching factor (connectivity)
        branching_factor_outbound = sum(adjacency_matrix,2)-1; % number of destination nodes per node (excluding self)
        branching_factor_inbound = [sum(adjacency_matrix,1)-1]'; % number of departing nodes per node (excluding self)
        max_branching_factor = max(branching_factor_inbound,branching_factor_outbound);
        idx_2_connected_nodes = find(max_branching_factor == 2); % all two connected nodes are through nodes
        % need to remove the allowlisted false through nodes from the list of 2 connected nodes
        is_false_through_node = ismember(idx_2_connected_nodes,false_through_nodes); % boolean array of which 2 connected nodes are false through nodes
        idx_2_connected_nodes = idx_2_connected_nodes(~is_false_through_node); % only keep idx of 2 connected nodes that aren't false through nodes
        continue % don't want to remove a false through node since it affords multiple paths to the same destination
    end
    % connect those two nodes (d and b) in the adjacency matrix
    adjacency_matrix(d_and_b, d_and_b) = 1; % note this line makes Adb, Abd, Add, and Abb =1
    % make an entry for d to b and set tri list to the other two tri lists
    triangle_chains{end+1,1} = d; % index of start in nodes
    triangle_chains{end,2} = b; % index of end in nodes
    triangle_chains{end,3} = [chain_dt(1:end-1), chain_tb]; % list of triangles between them
    % do this again for reverse direction
    triangle_chains{end+1,1} = b; % index of start in nodes
    triangle_chains{end,2} = d; % index of end in nodes
    triangle_chains{end,3} = [chain_bt(1:end-1), chain_td]; % list of triangles between them
    % delete the rows for d to t and t to b
    [triangle_chains{idx_chain_dt,3}] = deal([]);
    [triangle_chains{idx_chain_tb,3}] = deal([]);
    % do this again for reverse direction
    [triangle_chains{idx_chain_bt,3}] = deal([]);
    [triangle_chains{idx_chain_td,3}] = deal([]);
    %  remove the t node from the adjacency matrix
    adjacency_matrix(t, :) = zeros(1, size(adjacency_matrix,1));
    adjacency_matrix(:, t) = zeros(size(adjacency_matrix,2), 1);
    % remove from node list
    nodes(t) = nan;

    %% re-compute branching factor (connectivity)
    branching_factor_outbound = sum(adjacency_matrix,2)-1; % number of destination nodes per node (excluding self)
    branching_factor_inbound = [sum(adjacency_matrix,1)-1]'; % number of departing nodes per node (excluding self)
    max_branching_factor = max(branching_factor_inbound,branching_factor_outbound);
    idx_2_connected_nodes = find(max_branching_factor == 2); % all two connected nodes are through nodes
    % need to remove the allowlisted false through nodes from the list of 2 connected nodes
    is_false_through_node = ismember(idx_2_connected_nodes,false_through_nodes); % boolean array of which 2 connected nodes are false through nodes
    idx_2_connected_nodes = idx_2_connected_nodes(~is_false_through_node); % only keep idx of 2 connected nodes that aren't false through nodes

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
if flag_do_plots

    % This function is not given the places of the nodes, so the plot shows only
    % which nodes are joined
    figHandle = figure(figNum);
    clf(figHandle);
    axesHandle = axes('Parent',figHandle);
    plot(axesHandle, digraph(adjacency_matrix~=0,'omitselfloops'));
    title(axesHandle,'Nodes joined after removing through nodes');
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

% (none)
