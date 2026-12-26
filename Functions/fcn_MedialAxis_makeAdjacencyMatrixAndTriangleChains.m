function [adjacency_matrix, triangle_chains, nodes, xcc, ycc, tr] = fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(polytopes, resolution_scale, flag_do_plot, options)
% fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains
%
% This function forms the medial axis graph (composed of an adjacency matrix and
% the triangle_chains structure describing the edges) from a polytopes struct
% array.  The free space between the polytope obstacles is triangulated.  The
% circumcenters of the triangles are connected to form the medial axes.  The
% 3-connected triangles (i.e., where the medial axes branch) are considered nodes.
% The adjacency matrix tells which nodes are connected by medial axis edges. The
% triangle_chains data structure describes these edges.
%
% FORMAT:
%
%       [adjacency_matrix, triangle_chains, nodes, xcc, ycc, tr] = ...
%           fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains(...
%           polytopes, resolution_scale, (FigNum=figNum))
%
% The older form, with a 1 or 0 by position after the last input for a plot or
% none (flag_do_plot), still works. It will be removed later.
%
% INPUTS:
%
%   polytopes: the polytope struct array
%
%   resolution_scale: the multiplier for the minimum spacing between points for triangulation.
%       The medial axis graph is formed using Delaunay triangulation.  The default spacing of points
%       on obstacles used for forming triangles is half the minimum spacing between vertices (thus
%       even the smallest feature will be composed of 2 triangles).  In many cases this is too conservative
%       so the resolution_scale input allows the user to modify this default spacing.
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
%    tr: Qx3 triangulation.  See: https://www.mathworks.com/help/matlab/ref/triangulation.html#d126e1402901
%
% DEPENDENCIES:
%
%    fcn_MapGen_polytopesIncreaseVertexCount
%    fcn_MedialAxis_plotGraph
%
% EXAMPLES:
%
%    See the script: script_test_fcn_MedialAxis_makeAdjacencyMatrixAndTriangleChains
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
%
% 2026_12_23 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Calls fcn_MapGen_polytopesIncreaseVertexCount, the present name of
%   % fcn_MapGen_increasePolytopeVertexCount
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - The header gives this function's right name
% 2026_12_26 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - Moved from BoundedAStar to the MedialAxis repo
% - Fixed bug B004: the function stopped when the first corridor explored had
%   % no triangle between its two nodes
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
    polytopes
    resolution_scale
    flag_do_plot = [] % by position, as in older code: 1 to plot, 0 not to
    options.FigNum = [] % Figure to plot into; [] for no plot, -1 for fast mode
end

% The older form: a 1 asks for a plot, in a new figure
if isequal(flag_do_plot,1) && isempty(options.FigNum)
    newFigure = figure;
    options.FigNum = newFigure.Number;
elseif ~isempty(flag_do_plot) && ~isequal(flag_do_plot,0) && ~isequal(flag_do_plot,1)
    error('MedialAxis:makeAdjacencyMatrixAndTriangleChains:badOption','flag_do_plot must be 1 or 0. Better: leave it out, and give FigNum.');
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
        if ~isstruct(polytopes) || ~all(isfield(polytopes,{'vertices','xv','yv'})) || numel(polytopes)<2
            error('MedialAxis:makeAdjacencyMatrixAndTriangleChains:badPolytopes','polytopes must be a structure array with vertices, xv and yv: the room first, then the obstacles.');
        end
        if ~isnumeric(resolution_scale) || ~isscalar(resolution_scale) || ~(resolution_scale>0)
            error('MedialAxis:makeAdjacencyMatrixAndTriangleChains:badOption','resolution_scale must be one number above 0.');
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

%% interpolate polytope vertices
distances = diff([[polytopes.xv]',[polytopes.yv]']); % find side lengths in whole field
min_distance_between_verts = min(sqrt(sum(distances.*distances,2))); % the min of this is the smallest space between features
resolution = resolution_scale*min_distance_between_verts/2; % want even the smallest feature to be bisected
polytopes = fcn_MapGen_polytopesIncreaseVertexCount(polytopes, resolution); % interpolate sides

C = []; % initialize constriant matrix
P = []; % initialize points matrix
largest_idx = 0;
for poly_idx = 1:length(polytopes)
    P = [P; polytopes(poly_idx).vertices(1:end-1,:)]; % add poly verts to points
    % want to list every pair of points representing a polytope side as a constraint
    num_verts = size(polytopes(poly_idx).vertices,1)-1;
    C1 = [1:num_verts]'; % this will be points 1 through n
    C2 = [C1(2:end);C1(1)]; % C2 is equal to C1 with the order shifted by 1
    Ccomb = [C1 C2]; % this will be a table saying point 1 to 2 is a side, 2 to 3, etc.
    Ccomb = Ccomb + largest_idx; % shift the whole thing by the largest ID already in C so point IDs are global, not unique to this polytope onlyk
    C = [C; Ccomb]; % add constriants for this polytope to total constraint list
    largest_idx = max(max(C)); % update largest point ID in this polytope for use offsetting next polytope
end
x = P(:,1); % all x's
y = P(:,2); % all y's
DT = delaunayTriangulation(P,C); % perform constrained triangulation

inside = isInterior(DT); % identify triangles statisfying constriants C (i.e. tris within the boundary and outside polytopes, i.e. free space)
tr = triangulation(DT(inside,:),DT.Points); % keep only the triangles of free space, not the ones in polytopes
numt = size(tr,1); % numbe of triangles
T = (1:numt)'; % list of triangle idx
neigh = tr.neighbors(); % this indicates which triangles are connected to which other triangles
cc = circumcenter(tr); % get all circumcenters (centers of circumscribed circles)
nodes = find(~isnan(sum(neigh, 2))); % identify all 3 connected triangles (tris with no nan neighbor)
xcc = cc(:,1); % x coords of circumcenters
ycc = cc(:,2); % y coords of circumcenters
% make a plannable graph from triangulation
% identify the 3 connected triangles
adjacency_matrix = eye(length(nodes)); % set to 1 if chain of 2 connected triangles exists between three connected triangle node(i) and node(j)
triangle_chains = {}; % each row contains (i,1) start 3 connected tri, (i,2) end 3 connected tri, and (i,3) array of 2 connected tris between them
path_is_explored = zeros(length(nodes),3); % set to 1 when a direction is explored when node(i) neighbor(i,j) is explored
% while there is still a 0 in the path explored list...
while ~isempty(find(path_is_explored == 0))
    % find the first 0...it will be at i,j so we want nodes(i) in direction neigh(i,j)
    [r,c] = find(path_is_explored == 0);
    i = r(1);
    direction = c(1);

    tris_visited = []; % initialize triangles visited list
    tris_visited = [nodes(i)]; % pick one starting node
    % pick a direction from neighbors of the node triangle
    direction_choices = neigh(nodes(i),:); % there should be three directions leaving nodes(i)
    % next tri should just be neigh(node(i),j) the jth neightbor of node(i)
    next_tri = direction_choices(direction); % go a direction that hasn't been explored yet
    tris_visited = [tris_visited, next_tri];
    % no dead end unless the search below finds one. When the next triangle
    % is itself a node, there is no search
    is_dead_end = 0;
    % want to keep looking while the current triangle is not a 3 connected one
    % i.e. while the last triangle visited is not a node
    while ~ismember(tris_visited(end),nodes)
        % march down direction until hit a 3 connected triangle, noting every triangle on the way
        neighbors = neigh(next_tri,:); % find the neighbors of the current triangle, this is a 1x3 list of tri idx
        % whichever of the two neighbors we haven't visited, is the direction we didn't come from
        next_dir = find(~isnan(neighbors)&~ismember(neighbors,tris_visited)); % this will be an ID between 1 and 3
        % if there is no next neighbor satisfying (not nan) && (not already visited)
        % we can assume we hit a dead end and this whole chain can be removed
        if isempty(next_dir)
            % set the flag that indicates this was a dead end as this has special handling
            is_dead_end = 1;
            % break out of the while loop
            break
        else
            % otherwise we must have selected a 2 or three connected triangle
            is_dead_end =0;
        end
        next_tri = neighbors(next_dir); % update the next tiangle based on the valid direction ID
        tris_visited = [tris_visited, next_tri]; % append to the triangle visited list
    end % end triangle chain while loop
    % special dead end handling
    if is_dead_end
        % don't store the triangles
        % mark the direction as explored
        path_is_explored(i,direction) = 1;
        % don't udpate adjacency
        % reset dead end flag
        is_dead_end = 0;
        continue % to next unexplored direction
    end
    % store tris visited list in the triangle chains lookup table
    triangle_chains{end+1,1} = find(nodes==tris_visited(1)); % index of start in nodes
    triangle_chains{end,2} = find(nodes==tris_visited(end)); % index of end in nodes
    triangle_chains{end,3} = tris_visited; % list of triangles between them
    % note that the start and end of the triangle chain are "adjacent" in a graph sense
    adjacency_matrix(find(nodes==tris_visited(1)),find(nodes==tris_visited(end))) = 1;
    % flag the direction as explored
    path_is_explored(i,direction) = 1;
end % end direction while loop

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

    axesHandle = fcn_MedialAxis_plotGraph(triangle_chains, nodes, xcc, ycc, Polytopes=polytopes, FigNum=figNum);
    title(axesHandle,'Medial axis graph');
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
