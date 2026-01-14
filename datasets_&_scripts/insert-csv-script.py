import csv

# Configuración para nacimientos.csv (original)
CSV_FILE_NACIMIENTOS = "nacimientos.csv"
SQL_FILE_NACIMIENTOS_ANDALUCIA = "insert_nacimientos_andalucia_2010.sql"
SQL_FILE_NACIMIENTOS_NACIONAL = "insert_nacimientos_total_nacional_2010.sql"
TABLE_NAME_NACIMIENTOS = "Nacimientos"
COLUMNS_NACIMIENTOS = [
    "comunidad_autonoma",
    "edad_madre",
    "mes_nacimiento",
    "sexo",
    "periodo",
    "total"
]

# Configuración para muertes.csv
CSV_FILE_MUERTES = "muertes.csv"
SQL_FILE_MUERTES_ANDALUCIA = "insert_muertes_andalucia_2010.sql"
SQL_FILE_MUERTES_NACIONAL = "insert_muertes_total_nacional_2010.sql"
TABLE_NAME_MUERTES = "Muertes"
COLUMNS_MUERTES = [
    "comunidad_autonoma",
    "sexo",
    "edad",
    "periodo",
    "total"
]

# Configuración para matrimonios.csv
CSV_FILE_MATRIMONIOS = "matrimonios.csv"
SQL_FILE_MATRIMONIOS_ANDALUCIA = "insert_matrimonios_andalucia_2010.sql"
SQL_FILE_MATRIMONIOS_NACIONAL = "insert_matrimonios_total_nacional_2010.sql"
TABLE_NAME_MATRIMONIOS = "Matrimonios"
COLUMNS_MATRIMONIOS = [
    "total_nacional",
    "comunidad_autonoma",
    "sexo",
    "edad",
    "periodo",
    "total"
]
# Configuración general
SINGLE_INSERT = True  # True = un solo INSERT, False = múltiples lotes
GENERATE_NACIONAL_FILE = True  # Generar archivo adicional con Total Nacional
BATCH_SIZE = 500  # Solo usado si SINGLE_INSERT = False
MAX_RECORDS_PER_FILE = 100000
ADD_COMMITS = False  # Cambio: False = no añadir COMMIT (MySQL autocommit maneja esto)
FILTER_COMUNIDAD = "Andalucía"
FILTER_NACIONAL_NACIMIENTOS = "Total Nacional"  # Para nacimientos.csv
FILTER_NACIONAL_MUERTES = "Total"  # Para muertes.csv
FILTER_NACIONAL_MATRIMONIOS = "Total Nacional"  # Para matrimonios.csv
YEAR_FROM = 2010

def escape_sql(value):
    if not value or value.strip() == "" or value.strip() == '""':
        return "NULL"
    value = str(value).replace("'", "''")
    return f"'{value.strip()}'"

def process_csv_file(csv_file, table_name, columns, nacional_filter, file_prefix):
    """Procesa un archivo CSV y genera archivos SQL"""
    try:
        with open(csv_file, newline='', encoding="utf-8") as csvfile:
            reader = csv.reader(csvfile, delimiter=';')
            next(reader)  # saltar encabezado

            andalucia_values = []  # Lista para Andalucía
            nacional_values = []   # Lista para Total Nacional
            records_processed = 0
            andalucia_inserted = 0
            nacional_inserted = 0
            
            # Procesar todos los registros primero
            for i, row in enumerate(reader, 1):
                records_processed += 1
                
                # Verificar que la fila tenga suficientes columnas
                if len(row) < len(columns):
                    continue
                
                # Obtener el índice de la columna periodo según el CSV
                if csv_file == CSV_FILE_NACIMIENTOS:
                    # Para nacimientos.csv: Comunidades y Ciudades Autónomas;Edad de la madre;Mes;Sexo;Periodo;Total
                    periodo_idx = 4
                    comunidad_idx = 0
                    total_idx = 5
                elif csv_file == CSV_FILE_MUERTES:
                    # Para muertes.csv: Comunidades y Ciudades Autónomas;Sexo;Edad;Periodo;Total
                    periodo_idx = 3
                    comunidad_idx = 0
                    total_idx = 4
                elif csv_file == CSV_FILE_MATRIMONIOS:
                    # Para matrimonios.csv: Total Nacional;Comunidades y Ciudades Autónomas;Sexo;Edad;Periodo;Total
                    periodo_idx = 4
                    comunidad_idx = 1
                    total_idx = 5
                else:
                    continue
                    
                # Convertimos periodo a entero
                try:
                    año = int(row[periodo_idx].strip())
                except ValueError:
                    continue  # ignoramos filas inválidas

                # Filtrar solo años >= 2010
                if año < YEAR_FROM:
                    continue
                
                # Verificar si es Andalucía o Total Nacional
                if csv_file == CSV_FILE_MATRIMONIOS:
                    # Para matrimonios, Total Nacional está en la primera columna
                    # y la comunidad en la segunda columna (puede estar vacía para totales nacionales)
                    comunidad_value = row[comunidad_idx].strip() if comunidad_idx < len(row) else ""
                    total_nacional_value = row[0].strip() if len(row) > 0 else ""
                    
                    is_andalucia = FILTER_COMUNIDAD and FILTER_COMUNIDAD.lower() in comunidad_value.lower()
                    is_nacional = nacional_filter and nacional_filter.lower() in total_nacional_value.lower()
                else:
                    # Para nacimientos y muertes, buscar en la columna de comunidad
                    comunidad_value = row[comunidad_idx].strip() if comunidad_idx < len(row) else ""
                    is_andalucia = FILTER_COMUNIDAD and FILTER_COMUNIDAD.lower() in comunidad_value.lower()
                    is_nacional = nacional_filter and nacional_filter.lower() in comunidad_value.lower()
                
                # Si no es ninguno de los dos, saltar
                if not (is_andalucia or is_nacional):
                    continue

                # Limpiar el campo total (remover puntos de separación de miles)
                total_clean = row[total_idx].strip().replace(".", "").replace(",", "")
                total = total_clean if total_clean.isdigit() else "0"

                # Crear string de valores según el tipo de CSV
                if csv_file == CSV_FILE_NACIMIENTOS:
                    # Para nacimientos.csv
                    value_string = f"({escape_sql(row[0])}, {escape_sql(row[1])}, {escape_sql(row[2])}, {escape_sql(row[3])}, {año}, {total})"
                elif csv_file == CSV_FILE_MUERTES:
                    # Para muertes.csv
                    value_string = f"({escape_sql(row[0])}, {escape_sql(row[1])}, {escape_sql(row[2])}, {año}, {total})"
                elif csv_file == CSV_FILE_MATRIMONIOS:
                    # Para matrimonios.csv
                    value_string = f"({escape_sql(row[0])}, {escape_sql(row[1])}, {escape_sql(row[2])}, {escape_sql(row[3])}, {año}, {total})"
                
                # Añadir a la lista correspondiente
                if is_andalucia:
                    andalucia_values.append(value_string)
                    andalucia_inserted += 1
                
                if is_nacional:
                    nacional_values.append(value_string)
                    nacional_inserted += 1

            # Función para escribir archivo SQL
            def write_sql_file(filename, values, region_name):
                with open(filename, "w", encoding="utf-8") as sqlfile:
                    # Escribir header
                    sqlfile.write(f"-- Archivo generado automáticamente desde {csv_file}\n")
                    sqlfile.write(f"-- Región: {region_name} desde el año {YEAR_FROM}\n")
                    sqlfile.write(f"-- Total de registros: {len(values)}\n")
                    sqlfile.write(f"-- Generado el: {__import__('datetime').datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n")
                    
                    if SINGLE_INSERT and values:
                        # Un solo INSERT masivo
                        sqlfile.write(f"INSERT INTO {table_name} ({', '.join(columns)}) VALUES\n")
                        sqlfile.write(",\n".join(values))
                        sqlfile.write(";\n")
                        if ADD_COMMITS:
                            sqlfile.write("\nCOMMIT;\n")
                    elif values:
                        # Múltiples lotes (fallback)
                        for i in range(0, len(values), BATCH_SIZE):
                            batch = values[i:i + BATCH_SIZE]
                            sqlfile.write(f"INSERT INTO {table_name} ({', '.join(columns)}) VALUES\n")
                            sqlfile.write(",\n".join(batch))
                            sqlfile.write(";\n")
                            if ADD_COMMITS:
                                sqlfile.write("COMMIT;\n")
                            sqlfile.write("\n")

            # Generar archivos SQL
            andalucia_file = f"{file_prefix}_andalucia_2010.sql"
            nacional_file = f"{file_prefix}_total_nacional_2010.sql"
            
            if andalucia_values:
                write_sql_file(andalucia_file, andalucia_values, FILTER_COMUNIDAD)
            
            if GENERATE_NACIONAL_FILE and nacional_values:
                write_sql_file(nacional_file, nacional_values, nacional_filter)

            return {
                'processed': records_processed,
                'andalucia': andalucia_inserted,
                'nacional': nacional_inserted,
                'andalucia_file': andalucia_file if andalucia_values else None,
                'nacional_file': nacional_file if nacional_values else None
            }
            
    except FileNotFoundError:
        print(f"Error: No se encontró el archivo {csv_file}")
        return None
    except Exception as e:
        print(f"Error durante el procesamiento de {csv_file}: {e}")
        return None

# Procesar los tres archivos CSV
print("=== PROCESANDO ARCHIVOS CSV ===\n")

# Procesar nacimientos.csv (original)
print("1. Procesando nacimientos.csv...")
result_nacimientos = process_csv_file(
    CSV_FILE_NACIMIENTOS, 
    TABLE_NAME_NACIMIENTOS, 
    COLUMNS_NACIMIENTOS, 
    FILTER_NACIONAL_NACIMIENTOS,
    "insert_nacimientos"
)

if result_nacimientos:
    print(f"   - Registros procesados: {result_nacimientos['processed']}")
    print(f"   - Andalucía: {result_nacimientos['andalucia']} registros")
    print(f"   - Total Nacional: {result_nacimientos['nacional']} registros")
    if result_nacimientos['andalucia_file']:
        print(f"   - Archivo generado: {result_nacimientos['andalucia_file']}")
    if result_nacimientos['nacional_file']:
        print(f"   - Archivo generado: {result_nacimientos['nacional_file']}")

print()

# Procesar muertes.csv
print("2. Procesando muertes.csv...")
result_muertes = process_csv_file(
    CSV_FILE_MUERTES, 
    TABLE_NAME_MUERTES, 
    COLUMNS_MUERTES, 
    FILTER_NACIONAL_MUERTES,
    "insert_muertes"
)

if result_muertes:
    print(f"   - Registros procesados: {result_muertes['processed']}")
    print(f"   - Andalucía: {result_muertes['andalucia']} registros")
    print(f"   - Total Nacional: {result_muertes['nacional']} registros")
    if result_muertes['andalucia_file']:
        print(f"   - Archivo generado: {result_muertes['andalucia_file']}")
    if result_muertes['nacional_file']:
        print(f"   - Archivo generado: {result_muertes['nacional_file']}")

print()

# Procesar matrimonios.csv
print("3. Procesando matrimonios.csv...")
result_matrimonios = process_csv_file(
    CSV_FILE_MATRIMONIOS, 
    TABLE_NAME_MATRIMONIOS, 
    COLUMNS_MATRIMONIOS, 
    FILTER_NACIONAL_MATRIMONIOS,
    "insert_matrimonios"
)

if result_matrimonios:
    print(f"   - Registros procesados: {result_matrimonios['processed']}")
    print(f"   - Andalucía: {result_matrimonios['andalucia']} registros")
    print(f"   - Total Nacional: {result_matrimonios['nacional']} registros")
    if result_matrimonios['andalucia_file']:
        print(f"   - Archivo generado: {result_matrimonios['andalucia_file']}")
    if result_matrimonios['nacional_file']:
        print(f"   - Archivo generado: {result_matrimonios['nacional_file']}")

print(f"\n=== CONFIGURACIÓN UTILIZADA ===")
print(f"Filtros aplicados:")
print(f"  - Regiones: {FILTER_COMUNIDAD}")
print(f"  - Nacimientos - Nacional: {FILTER_NACIONAL_NACIMIENTOS}")
print(f"  - Muertes - Nacional: {FILTER_NACIONAL_MUERTES}")
print(f"  - Matrimonios - Nacional: {FILTER_NACIONAL_MATRIMONIOS}")
print(f"  - Desde año: {YEAR_FROM}")
print(f"Tipo de INSERT: {'Masivo (un solo statement)' if SINGLE_INSERT else f'Por lotes de {BATCH_SIZE}'}")
print(f"Generar archivos nacionales: {GENERATE_NACIONAL_FILE}")