@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumption View  for ZTF_ROL_ROQ_MIS'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #X,
    sizeCategory: #S,
    dataClass: #MIXED
}
@Metadata.allowExtensions: true
define view entity Z_C_ZTF_ROL_ROQ_MIS
  as select from ZTF_ROL_ROQ_MIS
  association [0..1] to ZC_C_MaterialStock_2 as _mat_stock on $projection.material = _mat_stock.Material 
                                                          and $projection.storage = _mat_stock.StorageLocation
{
  key material,
      material_des,
      material_type,
      @UI.hidden: true
      quan,
      @UI.hidden: true
      cuky,
      drugtype,
      leadtime,
      orderingcost,
      @Semantics.quantity.unitOfMeasure: 'quan'
      _mat_stock.TotalStockQty as stock,
      @Semantics.quantity.unitOfMeasure: 'quan'
      quantity,
      @Semantics.amount.currencyCode : 'cuky'
      tot_cost,
      @Semantics.amount.currencyCode : 'cuky'
      unit_cost,
      @Semantics.quantity.unitOfMeasure: 'quan'
      daliy_avg,
      @Semantics.quantity.unitOfMeasure: 'quan'
      reorder_lvl,
      case
      when reorder_lvl > 0 then 3     // Red
      else 3                       // Green
      end as reoCriticality,
      @Semantics.quantity.unitOfMeasure: 'quan'
      eoq,
      @Semantics.quantity.unitOfMeasure: 'quan'
      eoq_check,
      @Semantics.quantity.unitOfMeasure: 'quan'
      roq_check,

      @Semantics.quantity.unitOfMeasure: 'quan'
      roq,
      case
      when roq > 0 then 1     // Red
      else 1                       // Green
      end as roqCriticality,
      @Consumption.valueHelpDefinition: [{entity: { name: 'ZVH_STORAGE', element: 'value_low' },
           useForValidation: true
                               }]
      @Consumption.filter: {  multipleSelections: false, selectionType: #SINGLE}
      storage,
      _mat_stock
}  
