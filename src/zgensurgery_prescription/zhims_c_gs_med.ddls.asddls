@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for GS Medicine'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZHIMS_C_GS_MED
  as projection on zhims_i_zopd_GS_med
{
  key Zuid,
  key OpdBill,
  key Slno,
      @Consumption.valueHelpDefinition: [{ entity:{
          name: 'zvh_molecule_group', element: 'Moleculename'},
          additionalBinding: [{ localElement: 'Productstatus', element: 'Productstatus', usage: #RESULT }],
          distinctValues: true
          }]
      Medcinname,
      Productstatus,
      @Consumption.valueHelpDefinition: [{ entity:{
             name: 'ZVH_MED_ROUTE', element: 'text'},
             distinctValues: true
             }]
      Route,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_MED_DOSAGE', element: 'text'},
        distinctValues: true
        }]
      Dosage,

      Value,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_MED_DURN', element: 'text'},
        distinctValues: true
        }]
      Duration,
      @Consumption.valueHelpDefinition: [{ entity:{
        name: 'ZVH_MED_WHEN', element: 'text'},
        distinctValues: true
        }]
      Zwhen,
      @UI.multiLineText: true
      Note,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged,
      _presc : redirected to parent zhims_c_zgensurgery_pres
      //      _presc : redirected to parent zhims_c_zent_pres
}
