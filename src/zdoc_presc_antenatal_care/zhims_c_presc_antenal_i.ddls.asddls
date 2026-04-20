@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@EndUserText.label: 'Proj View for ZHIMS_I_PRESC_ANTENAL_I'
@Metadata.allowExtensions: true
//@Search.searchable: true
define view entity ZHIMS_C_PRESC_ANTENAL_I
  as projection on ZHIMS_I_PRESC_ANTENAL_I
{
  key Zuid,
  key OpdBill,
  key Itemno,
      predata,
      Zdate,
      Week,
      Place,
      Method,
      Weight,
      @Consumption.valueHelpDefinition: [{ entity:{
            name: 'ZVH_GENDER', element: 'value_low'},
            distinctValues: true,
            useForValidation: true
            }]
      Gernder,
      Complication,
      Feeding,
      Outcome,
      Zlcllastchanged,
      Zlastchanged,
      /* Associations */
      _anitem : redirected to parent ZHIMS_C_PRESC_ANTENAL
}
