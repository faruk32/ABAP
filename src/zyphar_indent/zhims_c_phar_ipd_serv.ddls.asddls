@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'C view of pharmacy ipd service'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZHIMS_C_PHAR_IPD_SERV
  provider contract transactional_query
  as projection on ZHIMS_I_PHAR_IPD_SERV
{
  @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      @Search.ranking: #HIGH
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_Molecule_group', element: 'Moleculename' },
      additionalBinding: [{ localElement: 'matnr', element: 'Matnr', usage:  #FILTER_AND_RESULT },
                          { localElement: 'Maktx', element: 'Maktx', usage:  #RESULT }
//                          { localElement: 'location', element: 'Location', usage:  #RESULT }
                          ],useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
  key Molecule,
  @UI.hidden: true
  key Itemno,
  @Consumption.valueHelpDefinition: [{entity: { name: 'ZI_Molecule_group', element: 'Matnr' },
      additionalBinding: [{ localElement: 'Molecule', element: 'Moleculename', usage:  #FILTER },
                           { localElement: 'Maktx', element: 'Maktx', usage:  #RESULT }
                          ],useForValidation: true}]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      Matnr,
      Maktx,
      Smatnr,
      @Search.defaultSearchElement: true
       @Search.fuzzinessThreshold: 0.7
       @Search.ranking: #HIGH
       @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_SER_IPD', entity.element: 'MaterialDescription',useForValidation: true ,
       additionalBinding: [
                                 {localElement: 'Smatnr', element: 'Material', usage: #RESULT},
                                 {localElement: 'Matgrp', element: 'ProductGroup', usage: #RESULT} ]
       } ]
       @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
      Sarvpackage,
      Matgrp,
      @Semantics.user.createdBy: true
      Zcreatedby,
      @Semantics.systemDateTime.createdAt: true
      Zcreatedat,
      @Semantics.user.lastChangedBy: true
      Zchngdby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Zlcllastchanged,
      @Semantics.systemDateTime.lastChangedAt: true
      Zlastchanged
}
