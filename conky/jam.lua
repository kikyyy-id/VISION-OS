require 'cairo'
pcall(require, 'cairo_xlib')

local function teks(cr, t, cx, y, ukuran, font)
  cairo_select_font_face(cr, font, CAIRO_FONT_SLANT_NORMAL, CAIRO_FONT_WEIGHT_NORMAL)
  cairo_set_font_size(cr, ukuran)
  local e = cairo_text_extents_t:create()
  cairo_text_extents(cr, t, e)
  cairo_move_to(cr, cx - e.width / 2 - e.x_bearing, y)
  cairo_show_text(cr, t)
end

function conky_jam()
  local w = conky_window
  if w == nil then return end
  local cs = cairo_xlib_surface_create(w.display, w.drawable, w.visual, w.width, w.height)
  local cr = cairo_create(cs)
  local hari = {"Minggu","Senin","Selasa","Rabu","Kamis","Jumat","Sabtu"}
  local bulan = {"Januari","Februari","Maret","April","Mei","Juni","Juli","Agustus","September","Oktober","November","Desember"}
  local d = os.date("*t")
  local jam = os.date("%H%M")
  local tengah = w.width / 2

  cairo_set_source_rgba(cr, 1, 1, 1, 1)
  teks(cr, hari[d.wday]..", "..d.day.." "..bulan[d.month].." "..d.year, tengah, 20, 16, "Montserrat")
  cairo_set_line_width(cr, 1)
  cairo_move_to(cr, tengah - 65, 33.5); cairo_line_to(cr, tengah + 65, 33.5); cairo_stroke(cr)

  local x = tengah - 195
  for i = 1, 5 do
    local lebar = (i == 3) and 22 or 87
    if i ~= 3 then
      cairo_set_source_rgba(cr, 0.72, 0.83, 0.94, 0.6)
      cairo_rectangle(cr, x + 0.5, 46.5, lebar, 146); cairo_stroke(cr)
    end
    cairo_set_source_rgba(cr, 1, 1, 1, 1)
    if i == 3 then
      teks(cr, ":", x + lebar / 2, 138, 66, "Montserrat Light")
    else
      local n = (i < 3) and i or i - 1
      teks(cr, jam:sub(n, n), x + lebar / 2, 156, 100, "Montserrat Light")
    end
    x = x + lebar + 5
  end

  teks(cr, "W E L C O M E   T O   V I S I O N   O S", tengah, 220, 14, "Montserrat")
  cairo_destroy(cr)
  cairo_surface_destroy(cs)
end
