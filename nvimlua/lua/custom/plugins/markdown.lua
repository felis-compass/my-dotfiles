local function add_table_row_separators()
	---@class render.md.render.Table
	---@field custom_row_separators? boolean
	local Render = require("render-markdown.render.markdown.table")

	if Render.custom_row_separators then
		return
	end
	
	Render.custom_row_separators = true

	local draw_border = Render.border
	
	---@diagnostic disable-next-line: duplicate-set-field
	function Render:border(wrapped)
		draw_border(self, wrapped)

		local rows, chars = self.data.rows, self.config.border

		local parts = vim.tbl_map(function(col)
			return chars[11]:rep(col.width)
		end, self.data.cols)

		local text = chars[4] .. table.concat(parts, chars[5]) .. chars[6]

		for i = 2, #rows - 1 do
			local separator = self:line():pad(self.data.layout.col):text(text, self.config.row)
			local line = self:indent():line(true):extend(separator):get()
			if wrapped[i] then
				table.insert(wrapped[i], line)
			else
				self.marks:add(self.config, "virtual_lines", rows[i].node.start_row, 0, { virt_lines = { line } })
			end
		end
	end
end

return {
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = { "markdown", "codecompanion" },
		keys = {
			{
				"<leader>tm",
				"<cmd>RenderMarkdown buf_toggle<CR>",
				ft = { "markdown", "codecompanion" },
				desc = "[T]oggle [M]arkdown render",
			},
		},
		config = function(_, opts)
			require("render-markdown").setup(opts)
			add_table_row_separators()
		end,
	},
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,
		opts = { image = { enabled = true } },
	},
	{
		"HakonHarnes/img-clip.nvim",
		opts = {
			filetypes = {
				codecompanion = {
					prompt_for_file_name = false,
					template = "[Image]($FILE_PATH)",
					use_absolute_path = true,
				},
			},
		},
	},
}
