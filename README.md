# Looker Dashboard: Forgotten Floride Race 50 EDA

![Python](https://img.shields.io/badge/Python-3.8+-blue.svg)
![Pandas](https://img.shields.io/badge/Pandas-2.0+-green.svg)
![MySQL](https://img.shields.io/badge/MySQL-8.0+-orange.svg)
![Looker](https://img.shields.io/badge/Looker%20Studio-Dashboard-red.svg)
![License](https://img.shields.io/badge/License-Educational-yellow.svg)
![Status](https://img.shields.io/badge/Status-Complete-brightgreen.svg)

## Overview

This project provides an exploratory data analysis (EDA) and dashboard for the Forgotten Floride Race 50 dataset. The analysis is performed in a Jupyter notebook and visualized using Looker Studio. The repository includes datasets, SQL queries, and dashboard images for reference.

## Dashboard Preview

![Looker Dashboard](Images/FF_Race_50_Looker_Dashboard.png)

_Interactive Looker Studio dashboard showing race analytics and participant insights_

## Repository Structure

- `FF_Race_50_EDA.ipynb`: Jupyter notebook containing the EDA process.
- `FF_Race_50.csv`, `FF_Race_50_updated.csv`, `ff_race_50_view.csv`: Datasets used for analysis.
- `MySQL_Commands.sql`: SQL scripts for data processing and view creation.
- `requirements.txt`: Python dependencies for the project.
- `.gitignore`: Git ignore file to exclude unnecessary files.
- `Images/`: Contains images and PDF of the Looker dashboard.

## Dataset Description

The dataset contains participant information from a marathon race held on **July 26th, 2025**. The data was collected from [UltraSignup](https://ultrasignup.com/results_event.aspx?did=114053) and processed for analysis.

### Dataset Features:

- **Place**: Overall finishing rank of the runner
- **First/Last**: Runner's first and last name
- **City/State**: Location information
- **Age**: Runner's age
- **Division/Gender**: Gender classification (M/F)
- **Time**: Marathon completion time in hh:mm:ss format
- **Total_Minutes**: Converted time in minutes for analysis

## Jupyter Notebook Analysis (`FF_Race_50_EDA.ipynb`)

The notebook provides comprehensive exploratory data analysis including:

### Data Processing:

- Time conversion from string format to minutes
- Data cleaning and preprocessing
- Age group categorization
- Full name creation from first and last names

### Key Code Snippets:

**1. Data Import and Initial Setup:**

```python
import numpy as np
import pandas as pd
from geopy.geocoders import Nominatim
from geopy.exc import GeocoderTimedOut

# Import the dataset
df = pd.read_csv('FF_Race_50.csv')
```

**2. Creating Full Name:**

```python
# Combine first and last name into a new column 'FullName'
df['FullName'] = df['First'] + ' ' + df['Last']
```

**3. Time Conversion to Minutes:**

```python
# Convert Time column to timedelta format
df['Time'] = pd.to_timedelta(df['Time'])

# Calculate total minutes and store in new column
df['Total_Minutes'] = df['Time'].dt.total_seconds() / 60
df['Total_Minutes'] = df['Total_Minutes'].round().astype('int64')
```

**4. Data Standardization:**

```python
# Rename Division to Gender for clarity
df.rename(columns={'Division': 'Gender'}, inplace=True)
```

**5. Geographic Data Processing:**

```python
# Function to get latitude and longitude from city/state
def get_lat_long(city, state):
    address = f"{city}, {state}"
    try:
        geolocator = Nominatim(user_agent="running", timeout=10)
        location = geolocator.geocode(address)
        if location:
            return location.latitude, location.longitude
        else:
            return None, None
    except GeocoderTimedOut:
        return None, None

# Apply the function to get coordinates
df['latitude'], df['longitude'] = zip(*df.apply(lambda x: get_lat_long(x['City'], x['State']), axis=1))

# Create combined lat/long column for visualization
df['latlong'] = df['latitude'].astype(str) + ', ' + df['longitude'].astype(str)
```

**6. Export Processed Data:**

```python
# Save the cleaned and enhanced dataset
df.to_csv('FF_Race_50_updated.csv', index=False)
```

### Analysis Insights:

- Performance comparison between male and female participants
- Age group analysis and performance trends
- Geographic distribution of participants
- Statistical summaries and visualizations
- Data quality assessment and missing value handling

### Visualizations:

- Distribution plots for race times
- Age vs performance analysis
- Gender-based performance comparisons
- State-wise participant representation

## MySQL Database Queries

The project includes SQL scripts for data analysis and view creation:

### Key Queries (`MySQL_Commands.sql`):

1. **State Representation**: Count of distinct states represented in the race

```sql
SELECT Count(Distinct State) as distinct_count
FROM ff_race_50_updated
```

![State Count Query Result](Images/MYSQL_Q1.png)

2. **Gender Performance**: Average completion time comparison between men and women

```sql
SELECT Gender, AVG(Total_minutes) as avg_time
FROM ff_race_50_updated
GROUP BY Gender
```

![Gender Performance Query Result](Images/MYSQL_Q2.png)

3. **Age Analysis**: Youngest and oldest participants by gender

```sql
SELECT Gender, Min(age) as youngest, Max(age) as oldest
FROM ff_race_50_updated
GROUP BY Gender
```

![Age Analysis Query Result](Images/MYSQL_Q3.png)

4. **Age Group Performance**: Average race time for different age brackets (20-29, 30-39, 40-49, 50-59, 60+)

```sql
WITH age_buckets AS (
SELECT total_minutes,
    case when age < 30 then 'age_20-29'
         when age < 40 then 'age_30-39'
         when age < 50 then 'age_40-49'
         when age < 60 then 'age_50-59'
    else 'age_60+' end as age_group
FROM ff_race_50_updated
)
SELECT age_group, AVG(total_minutes) avg_race_time
FROM age_buckets
GROUP BY age_group
```

![Age Group Performance Query Result](Images/MYSQL_Q4.png)

5. **Top Performers**: Top 3 male and female finishers with rankings

```sql
WITH gender_rank AS (
SELECT RANK() OVER (PARTITION BY Gender ORDER BY total_minutes ASC) as gender_rank,
fullname,
gender,
total_minutes
FROM ff_race_50_updated
)
SELECT *
FROM gender_rank
WHERE gender_rank < 4
ORDER BY total_minutes
```

![Top Performers Query Result](Images/MYSQL_Q5.png)

### Database View (`view_ff_race_50.sql`):

Creates a structured view with selected columns for dashboard visualization:

```sql
CREATE VIEW `view_ff_race_50` AS
SELECT
    FullName,
    Place,
    Time,
    Total_Minutes,
    City,
    State,
    Age,
    Gender,
    latlong
FROM
    ff_race_50_updated
```

![Database View Structure](Images/MYSQL_View.png)

This view includes:

- Full name, place, and time information
- Geographic data (city, state, lat/long coordinates)
- Demographic information (age, gender)

## Project Insights & Results

### Key Findings:

- Analysis of participant demographics and performance patterns
- Geographic distribution insights
- Age and gender-based performance trends

### Dashboard Features:

- Interactive filtering by age, gender, and location
- Performance metrics and rankings
- Visual representation of race data

![Dashboard Overview](Images/FF_Race_50_Looker_Dashboard.png)

_Complete dashboard view available as [PDF](Images/FF_Race_50_Looker_Dashboard.pdf)_

## Live Links & Resources

### 📊 Interactive Dashboard:

- **[Live Looker Dashboard](https://lookerstudio.google.com/reporting/283d6013-532e-4192-8c35-f8d22f75b209)** - Explore the interactive data visualization

### 📁 Data Source:

- **[Original Race Results](https://ultrasignup.com/results_event.aspx?did=102259)** - UltraSignup race data source

### 🎥 Tutorial Reference:

- **[Tutorial Video](https://www.youtube.com/watch?v=T-gh_dIpcWg&t=1423s)** - Educational resource used for project guidance

## Getting Started

1. **Clone this repository:**

   ```bash
   git clone <your-repo-url>
   cd Looker-Dashboard
   ```

2. **Install Python dependencies:**

   ```bash
   pip install -r requirements.txt
   ```

3. **Open the Jupyter notebook:**

   ```bash
   jupyter notebook FF_Race_50_EDA.ipynb
   ```

4. **Set up MySQL database:**

   - Import the CSV data into your MySQL database
   - Run the SQL scripts in `MySQL_Commands.sql`

5. **Explore the dashboard:**
   - Access the [live Looker dashboard](https://lookerstudio.google.com/reporting/283d6013-532e-4192-8c35-f8d22f75b209)
   - Refer to the `Images/` folder for static visuals

## Requirements

- Python (Jupyter Notebook)
- Libraries: pandas, numpy, matplotlib, seaborn
- MySQL (for running SQL scripts)
- Looker Studio (for dashboard visualization)

## Tools Used

### Data Analysis & Processing:

- **Jupyter Notebook** - Interactive data analysis and EDA
- **Python** - Primary programming language for data processing
- **Pandas** - Data manipulation and analysis
- **NumPy** - Numerical computing
- **Geopy** - Geographic data processing and coordinate conversion

### Database Management:

- **MySQL** - Database management system
- **MySQL Workbench** - Database design and SQL query execution
- **Microsoft SQL Server Management Studio** - Alternative SQL development environment

### Data Visualization:

- **Looker Studio (Google Data Studio)** - Interactive dashboard creation
- **Matplotlib/Seaborn** - Statistical data visualization in Python

### Development Environment:

- **VS Code** - Code editor and development environment
- **Google Colab** - Cloud-based Jupyter notebook environment
- **Git/GitHub** - Version control and repository hosting

### Data Sources:

- **UltraSignup** - Race results data source
- **Google Sheets** - Data preprocessing and cleaning

## Credits

- **Data Source**: [UltraSignup](https://ultrasignup.com/results_event.aspx?did=102259) - Forgotten Floride Race 50 results
- **Dashboard**: Created using Looker Studio
- **Tutorial Reference**: [YouTube Tutorial](https://www.youtube.com/watch?v=T-gh_dIpcWg&t=1423s)

## License

This project is for educational purposes. Please cite appropriately if you use any part of this work.

---

**⭐ If you found this project helpful, please consider giving it a star on GitHub!**
