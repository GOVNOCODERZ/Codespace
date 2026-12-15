object DataModule2: TDataModule2
  Height = 774
  Width = 1082
  object ADOConnection1: TADOConnection
    Connected = True
    ConnectionString = 
      'Provider=MSDASQL.1;Persist Security Info=False;Extended Properti' +
      'es="CHARSET=utf8mb4;COLUMN_SIZE_S32=1;DATABASE=goodsmanager;DB=g' +
      'oodsmanager;DRIVER=MySQL ODBC 8.0 Unicode Driver;NO_SCHEMA=1;POR' +
      'T=3306;PREFETCH=;SERVER=localhost;UID=root;USER=root"'
    Left = 152
    Top = 128
  end
  object T_goods_catalog: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    BeforePost = T_goods_catalogBeforePost
    AfterPost = T_goods_catalogAfterPost
    AfterDelete = T_goods_catalogAfterDelete
    TableName = 'goods_catalog'
    Left = 320
    Top = 112
    object T_goods_cataloggcName: TWideStringField
      FieldName = 'gcName'
      Size = 100
    end
    object T_goods_catalogIDtg: TIntegerField
      FieldName = 'IDtg'
    end
    object T_goods_cataloggcCost: TBCDField
      FieldName = 'gcCost'
      OnSetText = T_goods_cataloggcCostSetText
      Precision = 10
      Size = 2
    end
    object T_goods_catalogIDgc: TAutoIncField
      FieldName = 'IDgc'
      ReadOnly = True
    end
    object T_goods_cataloggcDescription: TWideStringField
      FieldName = 'gcDescription'
      Size = 255
    end
    object T_goods_cataloggcPhoto: TBlobField
      FieldName = 'gcPhoto'
    end
  end
  object T_type_goods: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'type_goods'
    Left = 320
    Top = 192
  end
  object T_suppliers_catalog: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    TableName = 'suppliers_catalog'
    Left = 320
    Top = 272
    object T_suppliers_catalogscName: TWideStringField
      FieldName = 'scName'
      OnGetText = T_suppliers_catalogscNameGetText
      Size = 50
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
    object T_suppliers_catalogIDsc: TAutoIncField
      FieldName = 'IDsc'
      ReadOnly = True
    end
    object T_suppliers_catalogscAddress: TWideStringField
      FieldName = 'scAddress'
      Size = 100
    end
  end
  object T_operations: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterPost = T_operationsAfterPost
    AfterDelete = T_operationsAfterDelete
    TableName = 'operations'
    Left = 320
    Top = 352
    object T_operationsIDoperation: TAutoIncField
      FieldName = 'IDoperation'
      ReadOnly = True
    end
    object T_operationsoDateTime: TDateTimeField
      FieldName = 'oDateTime'
    end
    object T_operationsoIsSale: TSmallintField
      FieldName = 'oIsSale'
    end
    object T_operationsIDsc: TIntegerField
      FieldName = 'IDsc'
    end
  end
  object T_op_goods_list: TADOTable
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    BeforePost = T_op_goods_listBeforePost
    AfterPost = T_op_goods_listAfterPost
    AfterDelete = T_op_goods_listAfterDelete
    IndexFieldNames = 'IDoperation'
    MasterFields = 'IDoperation'
    MasterSource = DS_T_operations
    TableName = 'op_goods_list'
    Left = 320
    Top = 432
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
    Left = 320
    Top = 512
  end
  object Q_v_goods_catalog: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterScroll = Q_v_goods_catalogAfterScroll
    Parameters = <>
    SQL.Strings = (
      'SELECT *'
      'FROM view_goods_catalog')
    Left = 832
    Top = 144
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
    Parameters = <>
    SQL.Strings = (
      'SELECT *'
      'FROM view_goods_operations')
    Left = 832
    Top = 232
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
    object Q_v_goods_operationsopType: TWideStringField
      FieldName = 'opType'
      Size = 8
    end
    object Q_v_goods_operationsscName: TWideStringField
      FieldName = 'scName'
      Size = 50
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
      'SELECT *'
      'FROM view_storage')
    Left = 832
    Top = 328
  end
  object DS_T_goods_catalog: TDataSource
    DataSet = T_goods_catalog
    Left = 484
    Top = 132
  end
  object DS_T_type_goods: TDataSource
    DataSet = T_type_goods
    Left = 464
    Top = 216
  end
  object DS_T_suppliers_catalog: TDataSource
    DataSet = T_suppliers_catalog
    Left = 472
    Top = 312
  end
  object DS_T_operations: TDataSource
    DataSet = T_operations
    Left = 464
    Top = 392
  end
  object DS_T_op_goods_list: TDataSource
    DataSet = T_op_goods_list
    Left = 472
    Top = 464
  end
  object DS_T_storage: TDataSource
    DataSet = T_storage
    Left = 472
    Top = 552
  end
  object DS_Q_v_storage: TDataSource
    DataSet = Q_v_storage
    Left = 952
    Top = 320
  end
  object DS_Q_v_goods_operations: TDataSource
    DataSet = Q_v_goods_operations
    Left = 968
    Top = 232
  end
  object DS_Q_v_goods_catalog: TDataSource
    DataSet = Q_v_goods_catalog
    Left = 960
    Top = 144
  end
  object DS_Q_v_operation_goods_list: TDataSource
    DataSet = Q_v_operation_goods_list
    Left = 952
    Top = 464
  end
  object DS_Q_v_operations_fullcost: TDataSource
    DataSet = Q_v_operations_fullcost
    Left = 960
    Top = 552
  end
  object DS_Q_v_selector_goods: TDataSource
    DataSet = Q_v_selector_goods
    Left = 944
    Top = 640
  end
  object Q_v_operation_goods_list: TADOQuery
    Active = True
    Connection = ADOConnection1
    CursorType = ctStatic
    AfterScroll = Q_v_operation_goods_listAfterScroll
    DataSource = DS_Q_v_goods_operations
    Parameters = <
      item
        Name = 'IDoperation'
        Attributes = [paNullable]
        DataType = ftInteger
        NumericScale = 96
        Precision = 255
        Value = 1
      end>
    SQL.Strings = (
      'SELECT *'
      'FROM view_operation_goods_list'
      'WHERE view_operation_goods_list.IDoperation = :IDoperation')
    Left = 768
    Top = 456
    object Q_v_operation_goods_listIDgc: TIntegerField
      FieldName = 'IDgc'
    end
    object Q_v_operation_goods_listocCount: TIntegerField
      FieldName = 'ocCount'
    end
    object Q_v_operation_goods_listIDoperation: TIntegerField
      FieldName = 'IDoperation'
    end
    object Q_v_operation_goods_listgcName: TWideStringField
      FieldName = 'gcName'
      Size = 100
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
    object Q_v_operation_goods_listgcCost: TBCDField
      FieldName = 'gcCost'
      Precision = 10
      Size = 2
    end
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
        NumericScale = 96
        Precision = 255
        Value = 1
      end>
    SQL.Strings = (
      'SELECT *'
      'FROM view_operations_fullcost'
      'WHERE view_operations_fullcost.IDoperation = :IDoperation')
    Left = 776
    Top = 560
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
        NumericScale = 96
        Precision = 255
        Value = 1
      end
      item
        Name = 'IDgcSelected'
        Attributes = [paNullable]
        DataType = ftString
        NumericScale = 96
        Precision = 255
        Size = 255
        Value = '1'
      end>
    SQL.Strings = (
      'SELECT IDgc, sNameCost, sCount'
      'FROM view_selector_goods'
      'WHERE view_selector_goods.IDgc NOT IN'
      '  (SELECT IDgc FROM view_operation_goods_list'
      '   WHERE view_operation_goods_list.IDoperation = :IDoperation)'
      'or view_selector_goods.IDgc = :IDgcSelected')
    Left = 768
    Top = 656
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
end
