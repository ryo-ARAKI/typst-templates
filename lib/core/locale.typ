#let japanese-text-regex = "[\\p{scx:Han}\\p{scx:Hira}\\p{scx:Kana}　！”＃＄％＆’（）*+，−．／：；＜＝＞？＠［＼］＾＿｀｛｜｝〜、。￥・]"

#let jp-spacing(it) = {
  let ghost = text(font: "Adobe Blank", "\u{375}")
  ghost
  it
  ghost
}
