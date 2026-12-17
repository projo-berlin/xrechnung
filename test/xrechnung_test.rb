require "test_helper"

describe Xrechnung do
  let(:doc) do
    Xrechnung::Document.new
  end

  it "has a version number" do
    refute_nil Xrechnung::VERSION
  end
  it "generates XML" do
    doc.id                       = "0815-99-1-a"
    doc.issue_date               = Date.parse("2020-08-21")
    doc.due_date                 = Date.parse("2020-08-31")
    doc.notes                    = ["#AAI#Rechnungsbetreff: Informationen zur Rechnung 1",
                                    "#AAI#Informationen zur Rechnung 2"]
    doc.tax_point_date           = Date.new(2021, 4, 20)
    doc.buyer_reference          = "9900 0000 - 1234 56 - 23"
    doc.purchase_order_reference = "0815-99-1"

    doc.billing_references = [
      Xrechnung::InvoiceDocumentReference.new(id: "Vorangegangene Rechnung 23423", issue_date: Date.new(2020, 4, 23)),
    ]

    doc.contract_document_reference_id = "23871349"
    doc.project_reference_id           = "Bauvorhaben Glücksstraße 4"

    doc.accounting_supplier_party          = build_party
    doc.accounting_supplier_party.endpoint = Xrechnung::Id.new("harry.hirsch@hhhtb.de", "EM")

    doc.accounting_customer_party = Xrechnung::Party.new(
      endpoint:           Xrechnung::Id.new("manfred.mustermann@bauamt.de", "EM"),
      postal_address:     Xrechnung::PostalAddress.new(
        street_name:            "Malerweg 2",
        additional_street_name: "Hinterhof A",
        city_name:              "Großstadt",
        postal_zone:            "01091",
        country_subentity:      "Sachsen",
        country_id:             "DE",
      ),
      party_identification: Xrechnung::PartyIdentification.new(
        id: "70012",
      ),
      party_legal_entity: Xrechnung::PartyLegalEntity.new(
        registration_name: "Bauamt GmbH & Co KG",
      ),
      contact:            Xrechnung::Contact.new(
        name:            "Manfred Mustermann",
        telephone:       "+49 12345 98 765 - 44",
        electronic_mail: "manfred.mustermann@bauamt.de",
      ),
    )

    doc.tax_representative_party = Xrechnung::Party.new(
      name:             "Donald Duck",
      postal_address:   Xrechnung::PostalAddress.new(
        street_name:            "Malerweg 2",
        additional_street_name: "Hinterhof A",
        city_name:              "Großstadt",
        postal_zone:            "01091",
        country_subentity:      "Sachsen",
        country_id:             "DE",
      ),
      party_tax_scheme: Xrechnung::PartyTaxScheme.new(
        company_id:    "DE123456789",
        tax_scheme_id: "VAT",
      ),
      nested:           false,
    )

    doc.payment_means = build_payment_means

    doc.payment_terms_note = "Zahlungsziel: 10 Tage nach Zugang der Rechnung"

    doc.tax_total = build_tax_total

    doc.legal_monetary_total = build_legal_monetary_total

    doc.invoice_lines << build_invoice_line

    doc.invoice_lines << Xrechnung::InvoiceLine.new(
      id:                    1,
      invoiced_quantity:     Xrechnung::Quantity.new(5, "XPP"),
      line_extension_amount: 1285.70,
      item:                  Xrechnung::Item.new(
        description:                     "Dichtungsfolie 2.5 mm stark, 1.5 m breit",
        name:                            "Dichtungsfolie",
        standard_item_identification_id: Xrechnung::Id.new("D4567890", "0160"),
        commodity_classification:        nil,
        classified_tax_category:         Xrechnung::TaxCategory.new(
          id:            "S",
          percent:       7,
          tax_scheme_id: "VAT",
        ),
      ),
      price:                 Xrechnung::Price.new(
        price_amount:     257.14,
        base_quantity:    Xrechnung::Quantity.new(1, "XPP"),
        allowance_charge: Xrechnung::AllowanceCharge.new(
          charge_indicator: false,
          amount:           0,
          base_amount:      257.14,
        ),
      ),
    )

    expected = File.read(File.join(FIXTURES, "xrechnung.xml"))

    # Remove XML comments
    expected.gsub!(/\s*<!--.+?-->/mi, "")

    assert_equal expected, doc.to_xml
  end

  it "omits tag if attribute is set to optional" do
    refute_includes doc.to_xml, "<cac:BillingReference"
  end

  it "states each preceding invoice (BG-3)" do
    doc.billing_references = [
      Xrechnung::InvoiceDocumentReference.new(id: "AR-001", issue_date: Date.new(2026, 3, 31)),
      Xrechnung::InvoiceDocumentReference.new(id: "AR-002", issue_date: Date.new(2026, 4, 30)),
    ]

    assert_includes(
      doc.to_xml(indent: 0),
      "<cac:BillingReference><cac:InvoiceDocumentReference><cbc:ID>AR-001</cbc:ID><cbc:IssueDate>2026-03-31</cbc:IssueDate>" \
      "</cac:InvoiceDocumentReference></cac:BillingReference>" \
      "<cac:BillingReference><cac:InvoiceDocumentReference><cbc:ID>AR-002</cbc:ID><cbc:IssueDate>2026-04-30</cbc:IssueDate>" \
      "</cac:InvoiceDocumentReference></cac:BillingReference>"
    )
  end

  it "states a document allowance (BG-20) with its VAT category between the payment terms and the VAT" do
    doc.payment_terms_note = "Zahlbar in 30 Tagen"
    doc.allowance_charges = [
      Xrechnung::AllowanceCharge.new(
        charge_indicator: false, reason: "Sicherheitseinbehalt", amount: 5000,
        tax_category: Xrechnung::TaxCategory.new(id: "S", percent: 19),
      ),
    ]
    doc.tax_total = Xrechnung::TaxTotal.new(tax_amount: Xrechnung::Currency::EUR(0), tax_subtotals: [])

    assert_includes(
      doc.to_xml(indent: 0),
      "</cac:PaymentTerms><cac:AllowanceCharge><cbc:ChargeIndicator>false</cbc:ChargeIndicator>" \
      "<cbc:AllowanceChargeReason>Sicherheitseinbehalt</cbc:AllowanceChargeReason>" \
      '<cbc:Amount currencyID="EUR">5000.00</cbc:Amount>' \
      "<cac:TaxCategory><cbc:ID>S</cbc:ID><cbc:Percent>19.00</cbc:Percent><cac:TaxScheme><cbc:ID>VAT</cbc:ID></cac:TaxScheme>" \
      "</cac:TaxCategory></cac:AllowanceCharge><cac:TaxTotal>"
    )
  end

  it "omits tax_representative_party" do
    doc.tax_representative_party = nil

    refute_includes doc.to_xml, "<cac:TaxRepresentativeParty"
  end

  it "sets defaults" do
    assert_includes doc.to_xml, "<cbc:InvoiceTypeCode>380</cbc:InvoiceTypeCode>"
  end
end
