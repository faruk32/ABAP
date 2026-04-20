@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Basic View for ZDOC_ACCO_OPD'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZHIMS_I_DOC_ACCO_OPD
  as select from zdoc_acco_opd

{
  key zuid,
  key doctorid,
  key payercat,
  key payerid,
      payer,
      docname,
      role,
      typecase,
      general_per,
      cardiology,
      hematologist,
      padeatrict,
      radiation,
      @Semantics.amount.currencyCode: 'cuky_field'
      radiation_fix,
      brachy,
      @Consumption.valueHelpDefinition: [ {
      entity.name: 'I_CurrencyStdVH',
      entity.element: 'Currency',
      useForValidation: true
      } ]
      cuky_field,
      @Semantics.amount.currencyCode: 'cuky_field'
      chemo,
      @Semantics.amount.currencyCode: 'cuky_field'
      pet_chrg_pat,
      @Semantics.amount.currencyCode: 'cuky_field'
      bladdercl,
      reference,
      @Semantics.amount.currencyCode: 'cuky_field'
      referal_fix_rate,
      @Semantics.amount.currencyCode: 'cuky_field'
      pshysiotherapy,
      @Semantics.user.createdBy: true
      zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      zcreatedat,
      @Semantics.user.lastChangedBy: true
      zchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      zlastchanged
}
