module Xrechnung
  # An allowance or charge, either on a line's price (BT-147, BT-148) or on the line itself
  # (BG-27, BG-28). A line allowance or charge needs a reason (BR-42, BR-44); a price allowance
  # has none.
  class AllowanceCharge
    include MemberContainer

    # @!attribute charge_indicator
    #   @return [TrueClass, FalseClass]
    member :charge_indicator, type: [TrueClass, FalseClass]

    # @!attribute reason
    #   @return [String]
    member :reason, type: String

    # @!attribute amount
    #   @return [Xrechnung::Currency]
    member :amount, type: Xrechnung::Currency

    # @!attribute base_amount
    #   @return [Xrechnung::Currency]
    member :base_amount, type: Xrechnung::Currency

    def initialize(**kwargs)
      kwargs[:amount]      = Currency::EUR(kwargs[:amount])
      kwargs[:base_amount] = Currency::EUR(kwargs[:base_amount]) unless kwargs[:base_amount].nil?
      super(**kwargs)
    end

    # noinspection RubyResolve
    def to_xml(xml)
      xml.cac :AllowanceCharge do
        xml.cbc :ChargeIndicator, charge_indicator
        xml.cbc :AllowanceChargeReason, reason if reason
        xml.cbc :Amount, *amount.xml_args
        xml.cbc :BaseAmount, *base_amount.xml_args if base_amount
      end
    end
  end
end
