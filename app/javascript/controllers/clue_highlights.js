export function highlightClue(element, clue, groups) {
  const ranges = []
  for (const [className, fragments] of groups) {
    for (const fragment of fragments) {
      if (!fragment) continue

      let start = clue.indexOf(fragment)
      while (start !== -1) {
        ranges.push({ start, end: start + fragment.length, className })
        start = clue.indexOf(fragment, start + fragment.length)
      }
    }
  }

  const boundaries = [...new Set([0, clue.length, ...ranges.flatMap(({ start, end }) => [start, end])])].sort((a, b) => a - b)
  const content = document.createDocumentFragment()
  for (let index = 1; index < boundaries.length; index++) {
    const start = boundaries[index - 1]
    const end = boundaries[index]
    const text = clue.slice(start, end)
    const matching = ranges.filter(range => range.start <= start && range.end >= end)
    if (matching.length === 0) {
      content.append(text)
    } else {
      const mark = document.createElement("mark")
      mark.classList.add(...matching.map(range => range.className))
      mark.textContent = text
      content.append(mark)
    }
  }
  element.replaceChildren(content)
}
