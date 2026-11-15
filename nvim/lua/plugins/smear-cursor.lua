-- Animated cursor: a red trail that streaks to wherever the cursor jumps.
return {
  'sphamba/smear-cursor.nvim',
  event = 'VeryLazy',
  opts = {
    cursor_color = '#ff0033',            -- red trail
    stiffness = 0.8,                     -- higher = head of the trail moves faster
    trailing_stiffness = 0.6,            -- higher = shorter, sharper tail
    distance_stop_animating = 0.5,
    smear_between_buffers = true,        -- animate when jumping between splits
    smear_between_neighbor_lines = true,
    smear_insert_mode = true,
  },
}
