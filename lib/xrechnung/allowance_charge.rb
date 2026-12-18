module Xrechnung
  # An allowance or charge on a line's price (BT-147, BT-148), on the line itself (BG-27, BG-28)
  # or on the document (BG-20, BG-21). A line or document allowance or charge needs a reason or a
  # reason code (BR-33, BR-38, BR-42, BR-44); a price allowance has neither. A document allowance
  # or charge also needs its VAT category (BR-32, BR-37).
  class AllowanceCharge
    include MemberContainer

    # @!attribute charge_indicator
    #   @return [TrueClass, FalseClass]
    member :charge_indicator, type: [TrueClass, FalseClass]

    # @!attribute reason_code
    #   A code from UNTDID 5189 (allowances) or UNTDID 7161 (charges).
    #   @return [String]
    member :reason_code, type: String

    # @!attribute reason
    #   @return [String]
    member :reason, type: String

    # @!attribute amount
    #   @return [Xrechnung::Currency]
    member :amount, type: Xrechnung::Currency

    # @!attribute base_amount
    #   @return [Xrechnung::Currency]
    member :base_amount, type: Xrechnung::Currency

    # @!attribute tax_category
    #   Only on the document (BT-95, BT-102).
    #   @return [Xrechnung::TaxCategory]
    member :tax_category, type: Xrechnung::TaxCategory

    def initialize(**kwargs)
      kwargs[:amount]      = Currency::EUR(kwargs[:amount])
      kwargs[:base_amount] = Currency::EUR(kwargs[:base_amount]) unless kwargs[:base_amount].nil?
      super(**kwargs)
    end

    # noinspection RubyResolve
    def to_xml(xml)
      xml.cac :AllowanceCharge do
        xml.cbc :ChargeIndicator, charge_indicator
        xml.cbc :AllowanceChargeReasonCode, reason_code if reason_code
        xml.cbc :AllowanceChargeReason, reason if reason
        xml.cbc :Amount, *amount.xml_args
        xml.cbc :BaseAmount, *base_amount.xml_args if base_amount
        tax_category&.to_xml(xml)
      end
    end
  end
end
