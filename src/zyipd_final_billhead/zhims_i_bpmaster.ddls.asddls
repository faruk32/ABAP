@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for BP Master data'
@Metadata.allowExtensions: true
define root view entity ZHIMS_I_BPMASTER
  as select from zbp_masterdata

{

        @Consumption.valueHelpDefinition: [{ entity: {name: 'ZVH_CUSTOMERLOCATION', element: 'value_low'}, useForValidation: true }]
  key   location       as Location,
@Consumption.valueHelpDefinition: [{ entity: {name: 'ZVH_BPROLE', element: 'value_low'}, useForValidation: true }]
  key   role           as Role,
  key   companycode    as Companycode,
  key   salesorg       as Salesorg,
  key   distchannel    as Distchannel,
  key   division       as Division,
        reconacc       as Reconacc,
        shortkey       as Shortkey,
        paymentterm    as Paymentterm,
        orderprob      as Orderprob,
        delivprior     as Delivprior,
        shipcondn      as Shipcondn,
        incoterms      as Incoterms,
        incotloc1      as Incotloc1,
        lgort          as Lgort,
        accassgngrpcus as Accassgngrpcus,
        joig           as Joig,
        josg           as Josg,
        jocg           as Jocg,
        joug           as Joug,
        jgos           as Jgos,
        jtc1           as Jtc1,
        sp             as Sp,
        sh             as Sh,
        bp             as Bp,
        py             as Py

}
