# Xrechnung

Xrechnung is a Ruby gem for generating XRechnung invoices and credit notes as UBL XML.
You can also export the same document as experimental Cross Industry Invoice (CII) XML
for ZUGFeRD or Factur-X workflows.

The output targets XRechnung 3.0. UBL invoices declare the XRechnung Extension profile,
while UBL credit notes and CII documents declare the standard XRechnung profile.

## Installation

This is a fork of [digineo/xrechnung](https://github.com/digineo/xrechnung). The `xrechnung`
gem on RubyGems is released from that repository and differs from the code documented here.
To use this fork, add it to your Gemfile and run `bundle install`.

```ruby
gem "xrechnung", github: "projo-berlin/xrechnung", branch: "master"
```

## Create an invoice

This example bills one unit of planning work for €1,000 plus €190 VAT.
Your application supplies the line amounts, tax breakdown and totals.
Xrechnung writes those values to XML without calculating or reconciling them.

Save the example as `invoice.rb` and run `bundle exec ruby invoice.rb`.
Replace the sample identifiers, addresses and payment details with your own data.

```ruby
require "xrechnung"

doc = Xrechnung::Document.new
doc.id = "RE-2026-0042"
doc.issue_date = Date.new(2026, 6, 15)
doc.due_date = Date.new(2026, 7, 15)
doc.invoice_type_code = 380
doc.buyer_reference = "04011000-12345-34"

doc.accounting_supplier_party = Xrechnung::Party.new(
  endpoint: Xrechnung::Id.new("buero@example.de", "EM"),
  postal_address: Xrechnung::PostalAddress.new(
    street_name: "Architektenweg 1", city_name: "Berlin", postal_zone: "10115", country_id: "DE"
  ),
  party_identification: Xrechnung::PartyIdentification.new(id: "LIEF-1"),
  party_legal_entity: Xrechnung::PartyLegalEntity.new(registration_name: "Musterbüro GmbH", company_id: "HRB 12345"),
  contact: Xrechnung::Contact.new(name: "Anna Architekt", telephone: "+49 30 111111", electronic_mail: "anna@example.de"),
  party_tax_scheme: Xrechnung::PartyTaxScheme.new(tax_scheme_id: "VAT", company_id: "DE123456789")
)

doc.accounting_customer_party = Xrechnung::Party.new(
  endpoint: Xrechnung::Id.new("rechnung@example.org", "EM"),
  postal_address: Xrechnung::PostalAddress.new(
    street_name: "Rathausstr. 5", city_name: "Berlin", postal_zone: "10178", country_id: "DE"
  ),
  party_legal_entity: Xrechnung::PartyLegalEntity.new(registration_name: "Bezirksamt Pankow"),
  party_tax_scheme: Xrechnung::PartyTaxScheme.new(tax_scheme_id: "VAT", company_id: "DE987654321")
)

doc.delivery = Xrechnung::Delivery.new(actual_delivery_date: Date.new(2026, 5, 31))

doc.payment_means = Xrechnung::PaymentMeans.new(
  payment_means_code: 58, payment_id: "RE-2026-0042",
  payee_financial_account: Xrechnung::PayeeFinancialAccount.new(
    id: "DE12500105170648489890", name: "Musterbüro GmbH", financial_institution_branch_id: "INGDDEFFXXX"
  )
)

doc.tax_total = Xrechnung::TaxTotal.new(
  tax_amount: Xrechnung::Currency::EUR(190),
  tax_subtotals: [
    Xrechnung::TaxSubtotal.new(
      taxable_amount: Xrechnung::Currency::EUR(1000),
      tax_amount: Xrechnung::Currency::EUR(190),
      tax_category: Xrechnung::TaxCategory.new(id: "S", percent: 19, tax_scheme_id: "VAT")
    ),
  ]
)

doc.legal_monetary_total = Xrechnung::LegalMonetaryTotal.new(
  line_extension_amount: 1000, tax_exclusive_amount: 1000, tax_inclusive_amount: 1190, payable_amount: 1190
)

doc.invoice_lines = [
  Xrechnung::InvoiceLine.new(
    id: 1,
    invoiced_quantity: Xrechnung::Quantity.new(1, "C62"),
    line_extension_amount: 1000,
    item: Xrechnung::Item.new(
      description: "Architektenleistung Leistungsphase 5",
      name: "Planungsleistung",
      commodity_classification: nil,
      classified_tax_category: Xrechnung::TaxCategory.new(id: "S", percent: 19, tax_scheme_id: "VAT")
    ),
    price: Xrechnung::Price.new(price_amount: 1000, base_quantity: Xrechnung::Quantity.new(1, "C62"))
  ),
]

File.write("invoice.xml", doc.to_xml)
```

`Document#to_xml` returns a string. Use `doc.to_xml(indent: 0)` for compact XML.
The defaults are invoice type `380` and currency `EUR`. Supply dates as Ruby
`Date` objects and monetary amounts in currency units, so `Xrechnung::Currency::EUR(190)`
represents €190.00.

## Create a credit note

Use the same document structure and set `invoice_type_code` to `381`.
For a full credit of the example invoice, append the following code to `invoice.rb`.

```ruby
credit = doc.dup
credit.id = "GS-2026-0042"
credit.issue_date = Date.new(2026, 6, 20)
credit.billing_references = [
  Xrechnung::InvoiceDocumentReference.new(id: doc.id, issue_date: doc.issue_date),
]
credit.invoice_type_code = 381
credit.due_date = nil

File.write("credit-note.xml", credit.to_xml)
```

The UBL serializer switches to `CreditNote`, `CreditNoteLine` and `CreditedQuantity`
automatically. XRechnung requires `payment_means` on credit notes too, but `to_xml` only
raises an `ArgumentError` for a missing one if a due date is set. The example uses a
shallow copy, so both documents share the same payment details, lines and totals.

## Export CII XML

To export the original invoice, append this line to the invoice example.

```ruby
File.write("invoice-cii.xml", Xrechnung::Cii::Serializer.new(doc).to_xml)
```

The CII serializer is experimental and silently omits some fields, including:

- the SEPA direct debit mandate and debited account (`payment_mandate`)
- party identifiers (`party_identification`), including the SEPA creditor identifier
- the attachment in `additional_document_reference`
- the tax representative
- the delivery party and address
- every preceding invoice in `billing_references` but the first, as CII allows only one

Pass attachments to the serializer instead.

```ruby
attachments = [
  { filename: "timesheet.pdf", name: "Timesheet", mime: "application/pdf", content: File.binread("timesheet.pdf") },
]
File.write("invoice-cii.xml", Xrechnung::Cii::Serializer.new(doc, attachments: attachments).to_xml)
```

Creating a PDF/A-3 file and embedding the XML are separate
steps outside this gem.

## Validation and development

Generating XML does not check all XRechnung business rules. Validate the output
against the profile required by your recipient before sending it.

From a checkout, run `bin/setup` to install dependencies and `bundle exec rake test`
to run the Minitest suite. See the tests for examples of
[SEPA direct debit](test/xrechnung/payment_means_test.rb),
[attachments](test/xrechnung/additional_document_reference_test.rb) and
[credit notes](test/xrechnung/credit_note_test.rb).

With Java 11 or newer installed, run `bundle exec rake validator:run` to download the validator
and scenarios and check **all XML files directly under `test/fixtures/`**.
To check the example invoice, copy `invoice.xml` into that directory first.
Reports are written to `validator/results/`.

## Contributing

Issues and pull requests are welcome on [GitHub](https://github.com/projo-berlin/xrechnung).
Please follow the [code of conduct](CODE_OF_CONDUCT.md).

## License

[MIT](LICENSE.txt)
