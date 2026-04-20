@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IPD Table Dump'
define root view entity ZI_IPD_TABLE_DUMP
  as select from zipd_table_dump

{
      @UI.lineItem: [{ position: 10, label: 'Admission Id' }]
  key admid         as Admid,
      @UI.lineItem: [{ position: 20, label: 'Admission Id' }]
  key patientid     as Patientid,
      @UI.lineItem: [{ position: 30, label: 'Extra Key' }]
  key extrakey      as Extrakey,
      @UI.lineItem: [{ position: 40, label: 'Adm curr date' }]
  key currentdate   as Currentdate,
      @UI.lineItem: [{ position: 50, label: 'Admission date' }]
      admissiondate as Admissiondate,
      @UI.lineItem: [{ position: 60, label: 'valid from' }]
      packvalidfrom as Packvalidfrom,
      @UI.lineItem: [{ position: 70, label: 'valid to' }]
      packvalidto   as Packvalidto,
      @UI.lineItem: [{ position: 80, label: 'Material Code' }]
      matnr         as Matnr,
      @UI.lineItem: [{ position: 90, label: 'Material Desc' }]
      matdesc       as Matdesc,
      @UI.lineItem: [{ position: 100, label: 'Material Group' }]
      matgrp        as Matgrp,
      @UI.lineItem: [{ position: 110, label: 'Bill Head' }]
      billhead      as Billhead,
      @UI.lineItem: [{ position: 120, label: 'Sub Bill Head' }]
      subbillhead   as Subbillhead,
      @UI.lineItem: [{ position: 130, label: 'Payer' }]
      payer         as Payer,
      @UI.lineItem: [{ position: 140, label: 'UHID' }]
      payeruhid     as Payeruhid,
      @UI.lineItem: [{ position: 150, label: 'Payer Name' }]
      payername     as Payername,
      //    @ui.lineItem: [{ position: 10, label: 'Admission Id' }]
      cukyfield     as Cukyfield,
      @Semantics.amount.currencyCode: 'Cukyfield'
      @UI.lineItem: [{ position: 160, label: 'Rate' }]
      rate          as Rate,
      @UI.lineItem: [{ position: 170, label: 'Consumable?' }]
      consumflag    as Consumflag

}
