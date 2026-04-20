@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View ZHIMS_I_SRV_REQ'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
define root view entity ZHIMS_C_SRV_REQ
  provider contract transactional_query
  as projection on ZHIMS_I_SRV_REQ
{
        @EndUserText.label: 'Service ID'
        @Search.defaultSearchElement: true
        @Search.fuzzinessThreshold: 0.7
        @Search.ranking: #HIGH
        @Consumption.valueHelpDefinition: [{ entity.name: 'ZVH_SER_IPD', entity.element: 'Material',useForValidation: true ,
        additionalBinding: [
        //                                 {localElement: 'Payer', element: 'payer', usage: #FILTER},
        //                                 {localElement: 'Payeruhid', element: 'uhid', usage: #FILTER},
        //                                 {localElement: 'Payerdes', element: 'pname', usage: #FILTER},
                                 {localElement: 'mat_des', element: 'MaterialDescription', usage: #FILTER_AND_RESULT} ]
        //                           {localElement: 'Charge', element: 'rate', usage: #RESULT},
        //                           {localElement: 'CukyField', element: 'cuky_field', usage: #RESULT},
        //                                 {localElement: 'Matgrp', element: 'ProductGroup', usage: #RESULT} ]
        } ]
        @Consumption.filter:{multipleSelections: false, selectionType: #SINGLE}
  key material,
        @EndUserText.label: 'Service Name'
        mat_des,
        @EndUserText.label: 'Sample Type'
        sample_type,
        @Semantics.user.createdBy: true
        @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'BusinessPartner'},
        distinctValues: true, useForValidation: true }]
        zcreatedby,
        @Semantics.systemDateTime.createdAt: true
        zcreatedat,
        @Semantics.user.lastChangedBy: true
        @Consumption.valueHelpDefinition: [{ entity:{ name: 'ZVH_USER', element: 'BusinessPartner'},
        distinctValues: true, useForValidation: true }]
        zchangedby,
        @Semantics.systemDateTime.localInstanceLastChangedAt: true
        zlcllastchanged,
        @Semantics.systemDateTime.lastChangedAt: true
        zlastchanged
}
