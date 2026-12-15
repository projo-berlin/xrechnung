require "test_helper"

describe Xrechnung::AllowanceCharge do
  it "generates xml" do
    assert_xml_fixture "allowance_charge", build_allowance_charge
  end
end
