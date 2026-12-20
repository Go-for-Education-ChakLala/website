import Foundation

/// Renders the existing CSS-only carousel and its automatic rotation.
enum CarouselRenderer {
    static func render(
        _ carousel: Carousel,
        number: Int = 0,
        height: Int = 66,
        duration: Int = 7
    ) -> String {
        let id = "carousel\(number)"
        let indices = carousel.images.indices

        let inputs = indices.map { index in
            let checked = index == carousel.images.startIndex ? " checked=\"checked\"" : ""
            return "<input class=\"carousel__activator\" type=\"radio\" name=\"\(id)\" id=\"\(number)\(letter(for: index))\"\(checked) />"
        }.joined(separator: "\n")

        let controls = indices.map { index in
            let previous = (index - 1 + carousel.images.count) % carousel.images.count
            let next = (index + 1) % carousel.images.count
            return """
            <div class="carousel__controls">
              <label class="carousel__control carousel__control--backward" for="\(number)\(letter(for: previous))" aria-label="Previous slide"></label>
              <label class="carousel__control carousel__control--forward" for="\(number)\(letter(for: next))" aria-label="Next slide"></label>
            </div>
            """
        }.joined(separator: "\n")

        let slides = carousel.images.map { image in
            "<li class=\"carousel__slide\" style=\"background-image: url('\(image.htmlEscaped)');\"></li>"
        }.joined(separator: "\n")

        let indicators = indices.map { index in
            "<label class=\"carousel__indicator\" for=\"\(number)\(letter(for: index))\" aria-label=\"Show slide \(index + 1)\"></label>"
        }.joined(separator: "\n")

        let dynamicCSS = indices.map { index in
            let position = index + 1
            let offset = index * 100
            return """
            .carousel__activator:nth-of-type(\(position)):checked ~ .carousel__track { transform: translateX(-\(offset)%); }
            .carousel__activator:nth-of-type(\(position)):checked ~ .carousel__controls:nth-of-type(\(position)) { display: block; opacity: 1; }
            .carousel__activator:nth-of-type(\(position)):checked ~ .carousel__indicators .carousel__indicator:nth-of-type(\(position)) { opacity: 1; }
            .carousel__track .carousel__slide:nth-of-type(\(position)) { transform: translateX(\(offset)%); }
            """
        }.joined(separator: "\n")

        return """
        <div class="carousel__holder" style="padding-bottom: \(height)%;">
          <div id="\(id)" class="carousel">
            \(inputs)
            \(controls)
            <div class="carousel__track">
              <ul>\(slides)</ul>
            </div>
            <div class="carousel__indicators">\(indicators)</div>
          </div>
        </div>
        <style>\(dynamicCSS)</style>
        <script>
        (function() {
          const carousel = document.getElementById('\(id)');
          if (!carousel) return;
          const activators = Array.from(carousel.querySelectorAll('.carousel__activator'));
          if (activators.length < 2) return;
          window.setInterval(function() {
            const current = activators.findIndex(input => input.checked);
            activators[(current + 1) % activators.length].checked = true;
          }, \(duration * 1000));
        })();
        </script>
        """
    }

    /// Spreadsheet-style labels preserve the original a…z IDs and extend to
    /// aa, ab, … for carousels of any size.
    private static func letter(for index: Int) -> String {
        var value = index + 1
        var result = ""
        while value > 0 {
            value -= 1
            let remainder = value % 26
            let scalar = UnicodeScalar(97 + remainder)!
            result = String(Character(scalar)) + result
            value /= 26
        }
        return result
    }
}
