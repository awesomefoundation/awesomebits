# Be sure to restart your server when you modify this file.

# Add new mime types for use in respond_to blocks:
# Mime::Type.register "text/richtext", :rtf

# Remove this fallback once we're on Rails 8.1, which registers both extensions.
Mime::Type.register "text/markdown", :md, [], %w[md markdown] unless Mime[:md]
