require "./spec_helper"

enum IntName
  Zero
  One
  Two
  Three
  Four
  Five
  Six
  Seven
  Eight
  Nine
  Ten
end

class Foo
  IncludeEnum.include_enum IntName, "I_"
  property value = I_Zero

  def initialize(value = nil)
    @value = value || @value
  end
end

class Bar
  include IncludeEnum
  include_enum IntName # no prefix

  # Why do I need to specify the type here?  Without it, it seems to think it's
  # nillable…

  property value : IntName

  def initialize(value : IntName? = nil)
    @value = case value
             when Nil
               Three
             when IntName
               value
             when Int
               IntName.new(value)
             else
               raise ArgumentError.new "invalid value: #{value.inspect}"
             end
  end
end

class OnlyTest
  include IncludeEnum
  include_enum IntName, only: {Zero, One, Two}
end

class ExceptTest
  include IncludeEnum
  include_enum IntName, except: {Six, Seven, Eight, Nine, Ten}
end

class OnlyWithPrefix
  IncludeEnum.include_enum IntName, "N_", only: {Three, Four}
end

describe IncludeEnum do
  it "works" do
    # These just test basic Enum operation, and won't ever fail
    IntName::Three.to_i.should eq 3

    IntName::Four.should eq IntName.new(4)

    # This tests that we get the right value in our prefixed assignment
    foo = Foo.new IntName::Two
    foo.value.should eq IntName::Two
    foo.value.to_i.should eq 2

    bar = Bar.new
    bar.value.should eq IntName::Three
    bar.value.to_i.should eq 3
    bar.value.should_not eq IntName::One
  end

  it "supports only" do
    OnlyTest::Zero.should eq IntName::Zero
    OnlyTest::One.should eq IntName::One
    OnlyTest::Two.should eq IntName::Two
    {{ OnlyTest.has_constant?("Three") }}.should be_false
    {{ OnlyTest.has_constant?("Ten") }}.should be_false
  end

  it "supports except" do
    ExceptTest::Zero.should eq IntName::Zero
    ExceptTest::Five.should eq IntName::Five
    {{ ExceptTest.has_constant?("Six") }}.should be_false
    {{ ExceptTest.has_constant?("Ten") }}.should be_false
  end

  it "supports only with prefix" do
    OnlyWithPrefix::N_Three.should eq IntName::Three
    OnlyWithPrefix::N_Four.should eq IntName::Four
    {{ OnlyWithPrefix.has_constant?("N_Zero") }}.should be_false
    {{ OnlyWithPrefix.has_constant?("N_Five") }}.should be_false
  end
end
