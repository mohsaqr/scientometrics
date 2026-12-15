// A reference figure can be opened at its original resolution on a small screen.
document.addEventListener("DOMContentLoaded", () => {
  document.querySelectorAll("main .r-plt img").forEach((image, index) => {
    if (image.closest("a")) return;
    const link = document.createElement("a");
    link.href = image.src;
    link.setAttribute("aria-label", `Open figure ${index + 1} at full size`);
    image.replaceWith(link);
    link.append(image);
  });
});
