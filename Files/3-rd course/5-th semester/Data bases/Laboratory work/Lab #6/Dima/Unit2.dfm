object DataModule2: TDataModule2
  Height = 480
  Width = 640
  object T_goods_catalog: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    BeforePost = T_goods_catalogBeforePost
    AfterPost = T_goods_catalogAfterPost
    AfterDelete = T_goods_catalogAfterDelete
    TableName = 'goods_catalog'
    Left = 112
    Top = 56
    object T_goods_catalogIDgc: TAutoIncField
      FieldName = 'IDgc'
      ReadOnly = True
    end
    object T_goods_cataloggcName: TWideStringField
      FieldName = 'gcName'
      Size = 100
    end
    object T_goods_catalogIDtg: TIntegerField
      FieldName = 'IDtg'
    end
    object T_goods_cataloggcDescription: TWideStringField
      FieldName = 'gcDescription'
      Size = 255
    end
    object T_goods_cataloggcPhoto: TBlobField
      FieldName = 'gcPhoto'
    end
    object T_goods_cataloggcCost: TBCDField
      FieldName = 'gcCost'
      OnSetText = T_goods_cataloggcCostSetText
      Precision = 10
      Size = 2
    end
  end
  object T_type_goods: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'type_goods'
    Left = 112
    Top = 112
  end
  object T_suppliers_catalog: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'suppliers_catalog'
    Left = 112
    Top = 168
    object T_suppliers_catalogIDsc: TAutoIncField
      FieldName = 'IDsc'
      ReadOnly = True
    end
    object T_suppliers_catalogscName: TWideStringField
      FieldName = 'scName'
      OnGetText = T_suppliers_catalogscNameGetText
      Size = 50
    end
    object T_suppliers_catalogscAddress: TWideStringField
      FieldName = 'scAddress'
      Size = 100
    end
    object T_suppliers_catalogscPhone: TWideStringField
      FieldName = 'scPhone'
      EditMask = '!\+7-000-000-0000;0;_'
      Size = 15
    end
    object T_suppliers_catalogscEmail: TWideStringField
      FieldName = 'scEmail'
      OnValidate = T_suppliers_catalogscEmailValidate
      Size = 50
    end
  end
  object T_operations: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterPost = T_operationsAfterPost
    AfterDelete = T_operationsAfterDelete
    TableName = 'operations'
    Left = 112
    Top = 224
  end
  object T_op_goods_list: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterPost = T_op_goods_listAfterPost
    AfterDelete = T_op_goods_listAfterDelete
    IndexFieldNames = 'IDoperation'
    MasterFields = 'IDoperation'
    MasterSource = DS_T_operations
    TableName = 'op_goods_list'
    Left = 112
    Top = 280
    object T_op_goods_listIDoperation: TIntegerField
      FieldName = 'IDoperation'
    end
    object T_op_goods_listIDgc: TIntegerField
      FieldName = 'IDgc'
    end
    object T_op_goods_listocCount: TIntegerField
      FieldName = 'ocCount'
      OnChange = T_op_goods_listocCountChange
    end
  end
  object T_storage: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'storage'
    Left = 112
    Top = 336
  end
  object DS_T_goods_catalog: TDataSource
    DataSet = T_goods_catalog
    Left = 264
    Top = 56
  end
  object DS_T_type_goods: TDataSource
    DataSet = T_type_goods
    Left = 264
    Top = 112
  end
  object DS_T_suppliers_catalog: TDataSource
    DataSet = T_suppliers_catalog
    Left = 264
    Top = 168
  end
  object DS_T_operations: TDataSource
    DataSet = T_operations
    Left = 264
    Top = 224
  end
  object DS_T_op_goods_list: TDataSource
    DataSet = T_op_goods_list
    Left = 264
    Top = 280
  end
  object DS_T_storage: TDataSource
    DataSet = T_storage
    Left = 264
    Top = 336
  end
  object Q_v_goods_catalog: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterScroll = Q_v_goods_catalogAfterScroll
    Parameters = <>
    SQL.Strings = (
      'SELECT * '
      'FROM view_goods_catalog')
    Left = 432
    Top = 56
    object Q_v_goods_catalogIDgc: TAutoIncField
      FieldName = 'IDgc'
      ReadOnly = True
    end
    object Q_v_goods_cataloggcName: TWideStringField
      FieldName = 'gcName'
      Size = 100
    end
    object Q_v_goods_catalogtgName: TWideStringField
      FieldName = 'tgName'
      Size = 50
    end
    object Q_v_goods_cataloggcDescription: TWideStringField
      FieldName = 'gcDescription'
      Size = 255
    end
    object Q_v_goods_cataloggcPhoto: TBlobField
      FieldName = 'gcPhoto'
    end
    object Q_v_goods_cataloggcCost: TBCDField
      FieldName = 'gcCost'
      Precision = 10
      Size = 2
    end
  end
  object Q_v_goods_operations: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterScroll = Q_v_goods_operationsAfterScroll
    Parameters = <>
    SQL.Strings = (
      'SELECT * '
      'FROM view_goods_operations')
    Left = 432
    Top = 112
    object Q_v_goods_operationsIDoperation: TAutoIncField
      FieldName = 'IDoperation'
      ReadOnly = True
    end
    object Q_v_goods_operationsoDateTime: TDateTimeField
      FieldName = 'oDateTime'
    end
    object Q_v_goods_operationsoIsSale: TSmallintField
      FieldName = 'oIsSale'
    end
    object Q_v_goods_operationsscName: TWideStringField
      FieldName = 'scName'
      Size = 50
    end
    object Q_v_goods_operationsopType: TWideStringField
      FieldName = 'opType'
      Size = 8
    end
    object Q_v_goods_operationsoFullCost: TFMTBCDField
      FieldName = 'oFullCost'
      Precision = 42
      Size = 2
    end
  end
  object Q_v_storage: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT * '
      'FROM view_storage')
    Left = 432
    Top = 168
  end
  object DS_Q_v_goods_catalog: TDataSource
    DataSet = Q_v_goods_catalog
    Left = 560
    Top = 56
  end
  object DS_Q_v_goods_operations: TDataSource
    DataSet = Q_v_goods_operations
    Left = 560
    Top = 112
  end
  object DS_Q_v_storage: TDataSource
    DataSet = Q_v_storage
    Left = 560
    Top = 168
  end
  object ADOConnection1: TADOConnection
    Connected = True
    ConnectionString = 
      'Provider=MSDASQL.1;Persist Security Info=False;Extended Properti' +
      'es="COLUMN_SIZE_S32=1;DATABASE=goodsmanager;DB=goodsmanager;DRIV' +
      'ER=MySQL ODBC 26.7 Unicode Driver;NO_SCHEMA=1;PORT=3306;SERVER=1' +
      '27.0.0.1;UID=root;USER=root"'
    DefaultDatabase = 'goodsmanager'
    LoginPrompt = False
    Left = 32
    Top = 16
  end
  object Q_v_operation_goods_list: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    DataSource = DS_Q_v_goods_operations
    Parameters = <
      item
        Name = 'IDoperation'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 255
        Value = 1
      end>
    SQL.Strings = (
      
        'SELECT * FROM view_operation_goods_list WHERE view_operation_goo' +
        'ds_list.IDoperation = :IDoperation')
    Left = 432
    Top = 232
    object Q_v_operation_goods_listIDoperation: TIntegerField
      FieldName = 'IDoperation'
    end
    object Q_v_operation_goods_listIDgc: TIntegerField
      FieldName = 'IDgc'
    end
    object Q_v_operation_goods_listocCount: TIntegerField
      FieldName = 'ocCount'
    end
    object Q_v_operation_goods_listgcName: TWideStringField
      FieldName = 'gcName'
      Size = 100
    end
    object Q_v_operation_goods_listgcCost: TBCDField
      FieldName = 'gcCost'
      Precision = 10
      Size = 2
    end
    object Q_v_operation_goods_listtgName: TWideStringField
      FieldName = 'tgName'
      Size = 50
    end
    object Q_v_operation_goods_listogcFCost: TFMTBCDField
      FieldName = 'ogcFCost'
      Precision = 20
      Size = 2
    end
  end
  object DS_Q_v_operation_goods_list: TDataSource
    DataSet = Q_v_operation_goods_list
    Left = 560
    Top = 224
  end
  object Q_v_operations_fullcost: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    DataSource = DS_T_operations
    Parameters = <
      item
        Name = 'IDoperation'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 255
        Value = 1
      end>
    SQL.Strings = (
      
        'SELECT * FROM view_operations_fullcost WHERE view_operations_ful' +
        'lcost.IDoperation = :IDoperation')
    Left = 432
    Top = 280
  end
  object DS_Q_v_operations_fullcost: TDataSource
    DataSet = Q_v_operations_fullcost
    Left = 560
    Top = 280
  end
  object Q_v_selector_goods: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    DataSource = DS_T_operations
    Parameters = <
      item
        Name = 'IDoperation'
        Attributes = [paNullable]
        DataType = ftInteger
        Precision = 255
        Value = 1
      end
      item
        Name = 'IDgcSelected'
        Attributes = [paNullable]
        DataType = ftString
        Precision = 255
        Size = 255
        Value = '-1'
      end>
    SQL.Strings = (
      
        'SELECT IDgc, sNameCost, sCount FROM view_selector_goods WHERE vi' +
        'ew_selector_goods.IDgc NOT IN (SELECT IDgc FROM view_operation_g' +
        'oods_list WHERE view_operation_goods_list.IDoperation = :IDopera' +
        'tion) OR view_selector_goods.IDgc = :IDgcSelected')
    Left = 432
    Top = 336
    object Q_v_selector_goodsIDgc: TAutoIncField
      FieldName = 'IDgc'
      ReadOnly = True
    end
    object Q_v_selector_goodssNameCost: TWideStringField
      FieldName = 'sNameCost'
      Size = 120
    end
    object Q_v_selector_goodssCount: TIntegerField
      FieldName = 'sCount'
      DisplayFormat = '"('#1044#1086#1089#1090#1091#1087#1085#1086' '#1085#1072' '#1089#1082#1083#1072#1076#1077':" 0 "'#1096#1090'.)"'
    end
  end
  object DS_Q_v_selector_goods: TDataSource
    DataSet = Q_v_selector_goods
    Left = 560
    Top = 336
  end
  object Q_avg_cost_by_type: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT'
      '  view_goods_catalog.tgName,'
      '  AVG(view_goods_catalog.gcCost) AS avgCost'
      'FROM view_goods_catalog'
      'GROUP BY view_goods_catalog.tgName')
    Left = 432
    Top = 392
  end
  object Q_sales_by_days: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT'
      '  CAST(view_goods_operations.oDateTime AS date) AS oSaleDate,'
      '  SUM(view_goods_operations.oFullCost) AS oDayCost'
      'FROM view_goods_operations'
      'WHERE view_goods_operations.oIsSale = 1'
      'GROUP BY oSaleDate')
    Left = 560
    Top = 392
  end
  object Q_storage_count: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    Parameters = <>
    SQL.Strings = (
      'SELECT *'
      'FROM view_storage')
    Left = 304
    Top = 392
  end
end
