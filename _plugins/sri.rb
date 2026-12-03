require 'digest'
require 'pathname'

module Jekyll
  # Liquid filters for generating base64-encoded Subresource Integrity (SRI) digests from files.
  module GetFileHash
    def sha512(input)
      digest_file(Digest::SHA512, input)
    end

    def sha384(input)
      digest_file(Digest::SHA384, input)
    end

    def sha256(input)
      digest_file(Digest::SHA256, input)
    end

    def sha1(input)
      digest_file(Digest::SHA1, input)
    end

    private

    def digest_file(digest_class, input)
      raw_path = input.to_s
      pathname = Pathname.new(raw_path)
      site = @context&.registers&.dig(:site)
      file_path = if pathname.relative? && site
                    site.in_source_dir(raw_path)
                  else
                    pathname.to_s
                  end
      digest_class.base64digest(File.read(file_path))
    end
  end

  # Liquid filters for generating base64-encoded digests from strings.
  module GetTextHash
    def sha512text(input)
      Digest::SHA512.base64digest(input.to_s.strip)
    end

    def sha384text(input)
      Digest::SHA384.base64digest(input.to_s.strip)
    end

    def sha256text(input)
      Digest::SHA256.base64digest(input.to_s.strip)
    end

    def sha1text(input)
      Digest::SHA1.base64digest(input.to_s.strip)
    end
  end
end

Liquid::Template.register_filter(Jekyll::GetFileHash)
Liquid::Template.register_filter(Jekyll::GetTextHash)
