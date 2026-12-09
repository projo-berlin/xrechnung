module Xrechnung
  class InvoiceLine
    include MemberContainer

    # @!attribute id
    #   The line identifier (BT-126), unique within the invoice. Any text, such as a position
    #   number like "1.2.3".
    #   @return [Integer, String]
    member :id, type: [Integer, String]

    # @!attribute invoiced_quantity
    #   @return [Xrechnung::Quantity]
    member :invoiced_quantity, type: Xrechnung::Quantity

    # @!attribute line_extension_amount
    #   @return [Xrechnung::Currency]
    member :line_extension_amount, type: Xrechnung::Currency

    # @!attribute allowance_charges
    #   The line's own allowances and charges (BG-27, BG-28).
    #   @return [Array<Xrechnung::AllowanceCharge>]
    member :allowance_charges, type: Array, default: []

    # @!attribute item
    #   @return [Xrechnung::Item]
    member :item, type: Xrechnung::Item

    # @!attribute price
    #   @return [Xrechnung::Price]
    member :price, type: Xrechnung::Price

    def initialize(**kwargs)
      kwargs[:line_extension_amount] = Currency::EUR(kwargs[:line_extension_amount])
      super(**kwargs)
    end

    # noinspection RubyResolve
    def to_xml(xml, credit_note: false)
      line, quantity = credit_note ? %i[CreditNoteLine CreditedQuantity] : %i[InvoiceLine InvoicedQuantity]
      xml.cac line do
        xml.cbc :ID, id
        xml.cbc quantity, invoiced_quantity.amount_to_s, unitCode: invoiced_quantity.unit_code
        xml.cbc :LineExtensionAmount, *line_extension_amount.xml_args
        allowance_charges.each { |allowance_charge| allowance_charge.to_xml(xml) }
        item&.to_xml(xml)
        price&.to_xml(xml)
      end
    end
  end
end
