@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View For CLABSI Main Bundle'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_EMR_CLABSI_MAIN_BUND
  as projection on ZHIMS_I_EMR_CLABSI_MAIN_BUND
{
  key zuuid,
  key admissionid,
  key itemno,
      maindate,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_EMR_SHIFT', element: 'value_low' },useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      mainshift,
      mainno_days,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      line_dressing,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      hand_hygine,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      scrab_thehub,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      pro_site,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      trans_dress,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      repla_dress,
      @Consumption.valueHelpDefinition: [{ entity:{
           name: 'zvh_checkbox', element: 'value_low'},
           distinctValues: true
           }]
      review_cath,
      sign_user,
      zcreatedby,
      zcreatedat,
      zchangedby,
      zlcllastchanged,
      zlastchanged,
      /* Associations */
      _parent : redirected to parent ZHIMS_C_EMR_CLABSI_PREVENT
}
