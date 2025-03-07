# PEPAdb Web Applications

This directory contains the web applications for PEPAdb (Prehistoric Europe's Personal Adornment database).

## Overview

The PEPAdb web interface consists of three main applications:

1. **Home**: Main landing page and project information
2. **Geoviewer**: Interactive map for visualizing archaeological data
3. **Database**: Searchable interface for querying archaeological records

## Directory Structure

```
html/
├── home/         # Home page application
│   ├── index.html        # Main HTML file
│   ├── css/              # Stylesheets
│   ├── js/               # JavaScript files
│   ├── json/             # JSON data files
│   └── imagenes_app/     # Images
├── geoviewer/    # Map viewer application
│   ├── map.html          # Main HTML file
│   ├── css/              # Stylesheets
│   └── js/               # JavaScript files
├── database/     # Database interface application
│   ├── database.html     # Main HTML file
│   └── css/              # Stylesheets
└── assets/       # Shared assets
```

## Home Application

### Purpose

The Home application serves as the landing page for the PEPAdb project and provides:

- Project overview and information
- Links to the Geoviewer and Database applications
- Information about the research team (QUANTAS)
- Documentation and resources
- Open data access information

### Technologies

- HTML5
- CSS3
- JavaScript
- Bootstrap 5

### Customization

To customize the Home application:

1. Edit `home/index.html` for content changes
2. Modify styles in `home/css/` directory
3. Update scripts in `home/js/` directory
4. Replace images in `home/imagenes_app/` directory

## Geoviewer Application

### Purpose

The Geoviewer is an interactive map application that visualizes archaeological data from the PEPAdb database:

- Displays archaeological structures on a map
- Shows raw material distribution
- Provides detailed information about each structure
- Allows filtering and searching

### Technologies

- HTML5
- CSS3
- JavaScript
- Leaflet.js (for mapping)
- Bootstrap 5 (for UI components)
- GeoServer WMS/WFS (for spatial data)

### Features

- Interactive map with zoom and pan controls
- Base map selection (OpenStreetMap)
- Search box for finding structures by name
- Pop-up windows with archaeological information
- Filtering by raw material type
- Data download options
- Print functionality
- GeoJSON import capability
- Legend and scale

### Data Flow

1. The application loads the map using Leaflet.js
2. Spatial data is fetched from GeoServer using WMS/WFS
3. When a user clicks on a structure, the application queries GeoServer for details
4. Filter operations are performed by sending filtered requests to GeoServer

### Customization

To customize the Geoviewer application:

1. Edit `geoviewer/map.html` for layout changes
2. Modify map configuration in JavaScript files
3. Update styles in `geoviewer/css/` directory
4. Adjust GeoServer layer names in the JavaScript code if needed

Example of modifying the map center and zoom level:

```javascript
// In geoviewer/js/map.js or similar
var map = L.map('map', {
  center: [40.0, -4.0], // Center on Spain
  zoom: 6, // Default zoom level
  layers: [osm], // Default base layer
});
```

## Database Application

### Purpose

The Database application provides a searchable interface to the archaeological records in the PEPAdb database:

- Allows users to search and filter archaeological data
- Displays detailed information about structures and artifacts
- Supports advanced queries
- Provides data export in multiple formats

### Technologies

- HTML5
- CSS3
- JavaScript
- Bootstrap 5
- Bootstrap Table
- AJAX for data fetching

### Features

- Search box for querying the database
- Advanced search with multiple criteria
- Column selection and sorting
- Pagination controls
- Data export in JSON, XML, CSV, TXT, and SQL formats
- Responsive design for mobile and desktop

### Data Flow

1. The application loads with an empty or default result set
2. User performs a search or filter operation
3. AJAX request is sent to the server (PostgreSQL function via API)
4. Results are returned and displayed in the table
5. User can further filter, sort, or export the data

### Customization

To customize the Database application:

1. Edit `database/database.html` for layout changes
2. Modify table configuration in JavaScript
3. Update styles in `database/css/` directory
4. Adjust API endpoints if needed

Example of modifying the table columns:

```javascript
// In database/js/table.js or similar
$('#table').bootstrapTable({
  columns: [
    {
      field: 'id',
      title: 'ID',
      sortable: true,
    },
    {
      field: 'structure',
      title: 'Structure Name',
      sortable: true,
    },
    {
      field: 'country',
      title: 'Country',
      sortable: true,
    },
    // Add or remove columns as needed
  ],
});
```

## Shared Assets

The `assets/` directory contains resources shared between applications:

- Common CSS styles
- Shared JavaScript libraries
- Logos and branding images
- Fonts
- Documentation files

## Development Guidelines

### General Best Practices

1. Keep HTML, CSS, and JavaScript in separate files
2. Use consistent naming conventions
3. Comment your code
4. Optimize images for web
5. Test on multiple browsers and devices

### Adding New Features

To add new features to the applications:

1. Create necessary HTML, CSS, and JavaScript files
2. Update the main HTML file to include new components
3. Test thoroughly before deployment

### Browser Compatibility

The applications are designed to work with modern browsers:

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

### Performance Considerations

For optimal performance:

1. Minimize HTTP requests
2. Compress and minify CSS and JavaScript
3. Optimize images
4. Use browser caching
5. Lazy load resources when possible

## Deployment

To deploy changes to the web applications:

1. Make your changes to the respective directories
2. Rebuild the Nginx container:
   ```bash
   docker compose up -d --build nginx
   ```

## Troubleshooting

### Common Issues

1. **Map not loading in Geoviewer**

   - Check browser console for JavaScript errors
   - Verify GeoServer is running and accessible
   - Check network requests for WMS/WFS errors

2. **Database search not working**

   - Check browser console for JavaScript errors
   - Verify PostgreSQL function is accessible
   - Check network requests for API errors

3. **Styling issues**
   - Verify CSS files are being loaded
   - Check for CSS conflicts
   - Test on different browsers

### Debugging Tools

- Browser Developer Tools (F12 in most browsers)
- Network tab to monitor API requests
- Console tab for JavaScript errors
- Elements tab for HTML/CSS inspection
