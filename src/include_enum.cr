# A Crystal module that creates local constants from an enum's values,
# allowing you to reference them without the `EnumType::` prefix.
#
# Can be used in two ways:
#
# **Direct call** (with optional prefix):
# ```
# class Renderer
#   IncludeEnum.include_enum Color, "C_"
#   # generates: C_Red = Color::Red, C_Green = Color::Green, ...
# end
# ```
#
# **Include the module first** (shorter syntax):
# ```
# class Renderer
#   include IncludeEnum
#   include_enum Color
#   # generates: Red = Color::Red, Green = Color::Green, ...
# end
# ```
#
# **Filter with `only` or `except`:**
# ```
# class Renderer
#   include IncludeEnum
#   include_enum Color, only: {Red, Blue}
#   include_enum Color, except: {Green}
# end
# ```
module IncludeEnum
  VERSION = {{ `shards version "{{__DIR__}}"`.stringify.chomp }}
  extend self

  # Creates a constant in the current scope for each value in *enum_type*.
  #
  # The optional *prefix* string is prepended to each constant name,
  # which is useful to avoid name collisions or to add a namespace hint.
  #
  # Use *only* to include only specific enum values, or *except* to
  # exclude specific values. These are mutually exclusive.
  #
  # ```
  # enum Direction
  #   North
  #   South
  #   East
  #   West
  # end
  #
  # class Navigator
  #   include IncludeEnum
  #   include_enum Direction, "DIR_"
  #   # Now DIR_North, DIR_South, DIR_East, DIR_West are available
  # end
  #
  # class NorthSouth
  #   include IncludeEnum
  #   include_enum Direction, only: {North, South}
  #   # Only North and South are available
  # end
  #
  # class NoWest
  #   include IncludeEnum
  #   include_enum Direction, except: {West}
  #   # North, South, and East are available
  # end
  # ```
  macro include_enum(enum_type, prefix = "", only = nil, except = nil)
    {% resolved = enum_type.resolve? %}
    {% if resolved == nil %}
      {% raise "include_enum: `#{enum_type}` could not be resolved to a type" %}
    {% elsif !(resolved < ::Enum) %}
      {% if resolved.class? %}
        {% raise "include_enum: `#{enum_type}` is not an Enum (it is a class)" %}
      {% elsif resolved.struct? %}
        {% raise "include_enum: `#{enum_type}` is not an Enum (it is a struct)" %}
      {% elsif resolved.module? %}
        {% raise "include_enum: `#{enum_type}` is not an Enum (it is a module)" %}
      {% else %}
        {% raise "include_enum: `#{enum_type}` is not an Enum" %}
      {% end %}
    {% end %}
    {% if only != nil && except != nil %}
      {% raise "include_enum: cannot use both `only` and `except` at the same time" %}
    {% end %}
    {% for enum_value in resolved.constants %}
      {% if only != nil %}
        {% if only.map(&.id).includes?(enum_value.id) %}
          {{ (prefix + enum_value.stringify).id }} = {{ enum_type.id }}::{{ enum_value.id }}
        {% end %}
      {% elsif except != nil %}
        {% if !except.map(&.id).includes?(enum_value.id) %}
          {{ (prefix + enum_value.stringify).id }} = {{ enum_type.id }}::{{ enum_value.id }}
        {% end %}
      {% else %}
        {{ (prefix + enum_value.stringify).id }} = {{ enum_type.id }}::{{ enum_value.id }}
      {% end %}
    {% end %}
  end
end
