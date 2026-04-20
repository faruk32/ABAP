@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'OPD Cardiology Medicine Projection View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZOPD_C_CARDIO_MEDICINE
  as projection on ZOPD_I_CARDIO_MEDICINE
{
  key zuuid,
  key Opdbill,
  key slno,
      predata,
      @Consumption.valueHelpDefinition: [{ entity:{
       name: 'zvh_molecule_group', element: 'Moleculename'},
       additionalBinding: [{ localElement: 'productstatus', element: 'Productstatus', usage: #RESULT }],
       distinctValues: true
       }]
      medcinname,
      productstatus,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_MED_ROUTE', element: 'text'},
      distinctValues: true
      }]
      route,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_MED_DOSAGE', element: 'text'},
      distinctValues: true
      }]
      dosage,
      value,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_MED_DURN', element: 'text'},
      distinctValues: true
      }]
      duration,
      @Consumption.valueHelpDefinition: [{ entity:{
      name: 'ZVH_MED_WHEN', element: 'text'},
      distinctValues: true
      }]
      zwhen,
      @UI.multiLineText: true
      note,
      zcreatedby,
      zcreatedat,
      zchngdby,
      zlcllastchanged,
      zlastchanged,
      /* Associations */
      _medi : redirected to parent ZOPD_C_CARDIOLOGY
}
