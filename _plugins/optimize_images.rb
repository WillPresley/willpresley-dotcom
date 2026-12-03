# frozen_string_literal: true

require "nokogiri"
require "uri"

module Jekyll
  # Adds loading="lazy", decoding="async", intrinsic width/height attributes,
  # and optional <picture> AVIF/WebP sources for local images in rendered HTML.
  module ImageOptimizer
    module_function

    def process(doc)
      return unless doc.output_ext == ".html"
      return if doc.url.to_s.start_with?("/static/")
      return if doc.output.nil? || !doc.output.include?("<img")

      site = doc.site
      parsed = Nokogiri::HTML::Document.parse(doc.output)
      changed = false

      parsed.css("img").each do |img|
        src = img["src"].to_s.strip
        next if src.empty? || src.start_with?("data:")

        if img["decoding"].nil?
          img["decoding"] = "async"
          changed = true
        end

        if img["loading"].nil? && !eager_image?(img)
          img["loading"] = "lazy"
          changed = true
        end

        local_rel = resolve_local_rel(src, site)
        next unless local_rel

        file_path = site.in_source_dir(local_rel)
        next unless File.file?(file_path)

        if img["width"].nil? && img["height"].nil?
          dims = image_dimensions(file_path)
          if dims
            img["width"] = dims[0].to_s
            img["height"] = dims[1].to_s
            changed = true
          end
        end

        if img.parent && img.parent.name != "picture"
          changed = true if wrap_picture_sources(parsed, img, src, file_path)
        end
      end

      doc.output = parsed.to_html if changed
    end

    def eager_image?(img)
      return true if img["fetchpriority"] == "high"

      img.ancestors.any? { |a| a["class"].to_s.split.include?("project-image-large") }
    end

    def resolve_local_rel(src, site)
      cleaned = src.split(/[?#]/, 2).first
      site_url = site.config["url"].to_s.chomp("/")
      baseurl = site.config["baseurl"].to_s.chomp("/")

      if !site_url.empty? && cleaned.start_with?("#{site_url}/")
        cleaned = cleaned.delete_prefix(site_url)
      elsif cleaned.start_with?("http://", "https://", "//")
        return nil
      end

      cleaned = cleaned.delete_prefix(baseurl) if !baseurl.empty? && cleaned.start_with?("#{baseurl}/")
      return nil unless cleaned.start_with?("/")

      URI.decode_www_form_component(cleaned.sub(%r{\A/+}, ""))
    rescue ArgumentError
      cleaned.sub(%r{\A/+}, "")
    end

    def wrap_picture_sources(doc, img, src, file_path)
      base_disk = file_path.sub(/\.[^.]+\z/, "")
      variants = [
        ["#{base_disk}.avif", "image/avif", ".avif"],
        ["#{base_disk}.webp", "image/webp", ".webp"]
      ].select { |disk_path, _, _| File.file?(disk_path) }

      return false if variants.empty?

      query_frag = src[/[?#].*\z/] || ""
      src_no_qf = src.split(/[?#]/, 2).first.sub(/\.[^.]+\z/, "")

      picture = Nokogiri::XML::Node.new("picture", doc)
      variants.each do |_, mime, ext|
        source = Nokogiri::XML::Node.new("source", doc)
        source["srcset"] = "#{src_no_qf}#{ext}#{query_frag}"
        source["type"] = mime
        picture.add_child(source)
      end

      img.replace(picture)
      picture.add_child(img)
      true
    end

    def image_dimensions(path)
      ext = File.extname(path).downcase
      case ext
      when ".png"
        png_dimensions(path)
      when ".gif"
        gif_dimensions(path)
      when ".jpg", ".jpeg"
        jpeg_dimensions(path)
      when ".webp"
        webp_dimensions(path)
      end
    rescue StandardError
      nil
    end

    def png_dimensions(path)
      File.open(path, "rb") do |f|
        header = f.read(24)
        return nil unless header && header.bytesize >= 24 && header[0, 8] == "\x89PNG\r\n\x1A\n".b

        header[16, 8].unpack("NN")
      end
    end

    def gif_dimensions(path)
      File.open(path, "rb") do |f|
        header = f.read(10)
        return nil unless header && header.bytesize >= 10 && (header[0, 6] == "GIF87a".b || header[0, 6] == "GIF89a".b)

        header[6, 4].unpack("vv")
      end
    end

    def jpeg_dimensions(path)
      File.open(path, "rb") do |f|
        return nil unless f.read(2) == "\xFF\xD8".b

        loop do
          byte = f.getbyte
          return nil if byte.nil?
          next unless byte == 0xFF

          marker = f.getbyte
          marker = f.getbyte while marker == 0xFF
          return nil if marker.nil?

          # Standalone markers without length
          next if marker.zero? || (marker >= 0xD0 && marker <= 0xD9)

          len_bytes = f.read(2)
          return nil unless len_bytes && len_bytes.bytesize == 2

          seg_len = len_bytes.unpack1("n")
          return nil if seg_len < 2

          # SOF0..SOF3, SOF5..SOF7, SOF9..SOF11, SOF13..SOF15
          if [0xC0, 0xC1, 0xC2, 0xC3, 0xC5, 0xC6, 0xC7, 0xC9, 0xCA, 0xCB, 0xCD, 0xCE, 0xCF].include?(marker)
            data = f.read(5)
            return nil unless data && data.bytesize == 5

            height, width = data[1, 4].unpack("nn")
            return [width, height]
          else
            f.seek(seg_len - 2, IO::SEEK_CUR)
          end
        end
      end
    end

    def webp_dimensions(path)
      File.open(path, "rb") do |f|
        header = f.read(30)
        return nil unless header && header.bytesize >= 30
        return nil unless header[0, 4] == "RIFF".b && header[8, 4] == "WEBP".b

        chunk = header[12, 4]
        case chunk
        when "VP8 ".b
          return nil unless header[23, 3] == "\x9D\x01\x2A".b

          w = header[26, 2].unpack1("v") & 0x3FFF
          h = header[28, 2].unpack1("v") & 0x3FFF
          [w, h]
        when "VP8L".b
          bits = header[21, 4].unpack1("V")
          w = (bits & 0x3FFF) + 1
          h = ((bits >> 14) & 0x3FFF) + 1
          [w, h]
        when "VP8X".b
          w = (header[24, 3] + "\x00".b).unpack1("V") + 1
          h = (header[27, 3] + "\x00".b).unpack1("V") + 1
          [w, h]
        end
      end
    end
  end
end

Jekyll::Hooks.register [:pages, :documents], :post_render do |doc|
  Jekyll::ImageOptimizer.process(doc)
end
