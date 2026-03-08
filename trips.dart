const ComponentFunction = function() { 
  // @section:imports @depends:[]
  const React = require('react');
  const { useState, useEffect, useContext, useMemo, useCallback } = React;
  const { View, Text, StyleSheet, ScrollView, TouchableOpacity, TextInput, Modal, Alert, Platform, StatusBar, ActivityIndicator, KeyboardAvoidingView, FlatList, Image } = require('react-native');
  const { MaterialIcons } = require('@expo/vector-icons');
  const { createBottomTabNavigator } = require('@react-navigation/bottom-tabs');
  // @end:imports

  // @section:theme @depends:[]
  const storageStrategy = 'local';
  const primaryColor = '#2563EB';
  const accentColor = '#3B82F6';
  const backgroundColor = '#F8FAFC';
  const cardColor = '#FFFFFF';
  const textPrimary = '#1E293B';
  const textSecondary = '#64748B';
  const designStyle = 'modern';
  // @end:theme

  // @section:navigation-setup @depends:[]
  const Tab = createBottomTabNavigator();
  // @end:navigation-setup

  // @section:ThemeContext @depends:[theme]
  const ThemeContext = React.createContext();
  const ThemeProvider = function(props) {
    const darkModeState = useState(false);
    const darkMode = darkModeState[0];
    const setDarkMode = darkModeState[1];
    
    const lightTheme = useMemo(function() {
      return {
        colors: {
          primary: primaryColor,
          accent: accentColor,
          background: backgroundColor,
          card: cardColor,
          textPrimary: textPrimary,
          textSecondary: textSecondary,
          border: '#E2E8F0',
          success: '#10B981',
          error: '#EF4444',
          warning: '#F59E0B'
        }
      };
    }, []);
    
    const darkTheme = useMemo(function() {
      return {
        colors: {
          primary: primaryColor,
          accent: accentColor,
          background: '#0F172A',
          card: '#1E293B',
          textPrimary: '#F1F5F9',
          textSecondary: '#CBD5E1',
          border: '#334155',
          success: '#10B981',
          error: '#EF4444',
          warning: '#F59E0B'
        }
      };
    }, []);
    
    const theme = darkMode ? darkTheme : lightTheme;
    
    const toggleDarkMode = useCallback(function() {
      setDarkMode(function(prev) { return !prev; });
    }, []);
    
    const value = useMemo(function() {
      return { theme: theme, darkMode: darkMode, toggleDarkMode: toggleDarkMode, designStyle: designStyle };
    }, [theme, darkMode, toggleDarkMode]);
    
    return React.createElement(ThemeContext.Provider, { value: value }, props.children);
  };
  
  const useTheme = function() { return useContext(ThemeContext); };
  // @end:ThemeContext

  // @section:HomeScreen-state @depends:[ThemeContext]
  const useHomeScreenState = function() {
    const themeContext = useTheme();
    const theme = themeContext.theme;
    
    const tripsState = useState([
      {
        id: '1',
        name: 'Paris Adventure',
        destination: 'Paris, France',
        startDate: '2024-03-15',
        endDate: '2024-03-22',
        activities: [
          { id: '1', name: 'Visit Eiffel Tower', date: '2024-03-15', time: '10:00', location: 'Champ de Mars', notes: 'Book tickets in advance' },
          { id: '2', name: 'Louvre Museum', date: '2024-03-16', time: '09:00', location: 'Rue de Rivoli', notes: 'See Mona Lisa' }
        ]
      },
      {
        id: '2',
        name: 'Tokyo Explorer',
        destination: 'Tokyo, Japan',
        startDate: '2024-04-10',
        endDate: '2024-04-17',
        activities: [
          { id: '3', name: 'Shibuya Crossing', date: '2024-04-10', time: '14:00', location: 'Shibuya', notes: 'Rush hour experience' }
        ]
      }
    ]);
    const trips = tripsState[0];
    const setTrips = tripsState[1];
    
    const selectedTripState = useState(null);
    const selectedTrip = selectedTripState[0];
    const setSelectedTrip = selectedTripState[1];
    
    const showTripDetailsState = useState(false);
    const showTripDetails = showTripDetailsState[0];
    const setShowTripDetails = showTripDetailsState[1];
    
    return { 
      theme: theme, 
      trips: trips, 
      setTrips: setTrips, 
      selectedTrip: selectedTrip, 
      setSelectedTrip: setSelectedTrip, 
      showTripDetails: showTripDetails, 
      setShowTripDetails: setShowTripDetails 
    };
  };
  // @end:HomeScreen-state

  // @section:HomeScreen-handlers @depends:[HomeScreen-state]
  const homeScreenHandlers = {
    openTripDetails: function(state, trip) {
      state.setSelectedTrip(trip);
      state.setShowTripDetails(true);
    },
    
    closeTripDetails: function(state) {
      state.setShowTripDetails(false);
      state.setSelectedTrip(null);
    },
    
    deleteTrip: function(state, tripId) {
      const confirmDelete = function() {
        state.setTrips(function(prev) {
          return prev.filter(function(trip) { return trip.id !== tripId; });
        });
      };
      
      if (Platform.OS === 'web') {
        if (window.confirm('Are you sure you want to delete this trip?')) {
          confirmDelete();
        }
      } else {
        Alert.alert('Delete Trip', 'Are you sure you want to delete this trip?', [
          { text: 'Cancel', style: 'cancel' },
          { text: 'Delete', style: 'destructive', onPress: confirmDelete }
        ]);
      }
    }
  };
  // @end:HomeScreen-handlers

  // @section:HomeScreen-TripCard @depends:[styles]
  const renderTripCard = function(trip, theme, onPress, onDelete) {
    const daysDiff = Math.ceil((new Date(trip.endDate) - new Date(trip.startDate)) / (1000 * 60 * 60 * 24)) + 1;
    
    return React.createElement(TouchableOpacity, {
      key: trip.id,
      style: [styles.tripCard, { backgroundColor: theme.colors.card, borderColor: theme.colors.border }],
      onPress: function() { onPress(trip); },
      componentId: 'trip-card-' + trip.id
    },
      React.createElement(Image, {
        source: { uri: 'IMAGE:travel-destination-cityscape' },
        style: styles.tripCardImage,
        componentId: 'trip-image-' + trip.id
      }),
      React.createElement(View, { style: styles.tripCardContent, componentId: 'trip-content-' + trip.id },
        React.createElement(View, { style: styles.tripCardHeader, componentId: 'trip-header-' + trip.id },
          React.createElement(View, { style: styles.tripCardTitleContainer, componentId: 'trip-title-container-' + trip.id },
            React.createElement(Text, {
              style: [styles.tripCardTitle, { color: theme.colors.textPrimary }],
              componentId: 'trip-title-' + trip.id
            }, trip.name),
            React.createElement(Text, {
              style: [styles.tripCardDestination, { color: theme.colors.textSecondary }],
              componentId: 'trip-destination-' + trip.id
            }, trip.destination)
          ),
          React.createElement(TouchableOpacity, {
            style: styles.deleteButton,
            onPress: function() { onDelete(trip.id); },
            componentId: 'trip-delete-' + trip.id
          },
            React.createElement(MaterialIcons, {
              name: 'delete',
              size: 20,
              color: theme.colors.error,
              componentId: 'trip-delete-icon-' + trip.id
            })
          )
        ),
        React.createElement(View, { style: styles.tripCardDetails, componentId: 'trip-details-' + trip.id },
          React.createElement(View, { style: styles.tripCardDetailItem, componentId: 'trip-dates-' + trip.id },
            React.createElement(MaterialIcons, {
              name: 'date-range',
              size: 16,
              color: theme.colors.textSecondary,
              componentId: 'trip-date-icon-' + trip.id
            }),
            React.createElement(Text, {
              style: [styles.tripCardDetailText, { color: theme.colors.textSecondary }],
              componentId: 'trip-date-text-' + trip.id
            }, daysDiff + ' days')
          ),
          React.createElement(View, { style: styles.tripCardDetailItem, componentId: 'trip-activities-' + trip.id },
            React.createElement(MaterialIcons, {
              name: 'event',
              size: 16,
              color: theme.colors.textSecondary,
              componentId: 'trip-activity-icon-' + trip.id
            }),
            React.createElement(Text, {
              style: [styles.tripCardDetailText, { color: theme.colors.textSecondary }],
              componentId: 'trip-activity-text-' + trip.id
            }, trip.activities.length + ' activities')
          )
        )
      )
    );
  };
  // @end:HomeScreen-TripCard

  // @section:HomeScreen-TripDetailsModal @depends:[styles]
  const renderTripDetailsModal = function(visible, trip, theme, onClose) {
    if (!trip) return null;
    
    const activitiesByDate = {};
    trip.activities.forEach(function(activity) {
      if (!activitiesByDate[activity.date]) {
        activitiesByDate[activity.date] = [];
      }
      activitiesByDate[activity.date].push(activity);
    });
    
    const dates = Object.keys(activitiesByDate).sort();
    
    return React.createElement(Modal, {
      visible: visible,
      animationType: 'slide',
      transparent: true,
      onRequestClose: onClose,
      componentId: 'trip-details-modal'
    },
      React.createElement(View, { style: styles.modalOverlay, componentId: 'modal-overlay' },
        React.createElement(View, { 
          style: [styles.modalContent, { backgroundColor: theme.colors.card }], 
          componentId: 'modal-content' 
        },
          React.createElement(View, { style: styles.modalHeader, componentId: 'modal-header' },
            React.createElement(Text, {
              style: [styles.modalTitle, { color: theme.colors.textPrimary }],
              componentId: 'modal-title'
            }, trip.name),
            React.createElement(TouchableOpacity, {
              style: styles.modalCloseButton,
              onPress: onClose,
              componentId: 'modal-close'
            },
              React.createElement(MaterialIcons, {
                name: 'close',
                size: 24,
                color: theme.colors.textPrimary,
                componentId: 'modal-close-icon'
              })
            )
          ),
          React.createElement(ScrollView, { 
            style: styles.modalScrollView,
            contentContainerStyle: { paddingBottom: Platform.OS === 'web' ? 20 : 20 },
            componentId: 'modal-scroll'
          },
            React.createElement(Image, {
              source: { uri: 'IMAGE:scenic-travel-landscape' },
              style: styles.modalTripImage,
              componentId: 'modal-trip-image'
            }),
            React.createElement(Text, {
              style: [styles.modalDestination, { color: theme.colors.textSecondary }],
              componentId: 'modal-destination'
            }, trip.destination),
            React.createElement(Text, {
              style: [styles.modalDateRange, { color: theme.colors.textSecondary }],
              componentId: 'modal-date-range'
            }, trip.startDate + ' - ' + trip.endDate),
            React.createElement(View, { style: styles.modalActivitiesContainer, componentId: 'modal-activities' },
              React.createElement(Text, {
                style: [styles.modalSectionTitle, { color: theme.colors.textPrimary }],
                componentId: 'modal-activities-title'
              }, 'Itinerary'),
              dates.map(function(date) {
                return React.createElement(View, {
                  key: date,
                  style: styles.dayContainer,
                  componentId: 'day-container-' + date
                },
                  React.createElement(Text, {
                    style: [styles.dayTitle, { color: theme.colors.primary }],
                    componentId: 'day-title-' + date
                  }, new Date(date).toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric' })),
                  activitiesByDate[date].map(function(activity) {
                    return React.createElement(View, {
                      key: activity.id,
                      style: [styles.activityCard, { backgroundColor: theme.colors.background, borderColor: theme.colors.border }],
                      componentId: 'activity-card-' + activity.id
                    },
                      React.createElement(View, { style: styles.activityHeader, componentId: 'activity-header-' + activity.id },
                        React.createElement(Text, {
                          style: [styles.activityTime, { color: theme.colors.primary }],
                          componentId: 'activity-time-' + activity.id
                        }, activity.time),
                        React.createElement(Text, {
                          style: [styles.activityName, { color: theme.colors.textPrimary }],
                          componentId: 'activity-name-' + activity.id
                        }, activity.name)
                      ),
                      React.createElement(Text, {
                        style: [styles.activityLocation, { color: theme.colors.textSecondary }],
                        componentId: 'activity-location-' + activity.id
                      }, activity.location),
                      activity.notes ? React.createElement(Text, {
                        style: [styles.activityNotes, { color: theme.colors.textSecondary }],
                        componentId: 'activity-notes-' + activity.id
                      }, activity.notes) : null
                    );
                  })
                );
              })
            )
          )
        )
      )
    );
  };
  // @end:HomeScreen-TripDetailsModal

  // @section:HomeScreen @depends:[HomeScreen-state,HomeScreen-handlers,HomeScreen-TripCard,HomeScreen-TripDetailsModal,styles]
  const HomeScreen = function() {
    const state = useHomeScreenState();
    const handlers = homeScreenHandlers;
    
    return React.createElement(View, {
      style: [styles.container, { backgroundColor: state.theme.colors.background }],
      componentId: 'home-screen'
    },
      React.createElement(View, { style: styles.header, componentId: 'home-header' },
        React.createElement(Text, {
          style: [styles.headerTitle, { color: state.theme.colors.textPrimary }],
          componentId: 'home-header-title'
        }, 'My Trips'),
        React.createElement(Text, {
          style: [styles.headerSubtitle, { color: state.theme.colors.textSecondary }],
          componentId: 'home-header-subtitle'
        }, 'Plan and manage your travel adventures')
      ),
      React.createElement(ScrollView, {
        style: styles.scrollView,
        contentContainerStyle: { paddingBottom: Platform.OS === 'web' ? 90 : 100 },
        componentId: 'home-scroll'
      },
        state.trips.length === 0 ? React.createElement(View, { style: styles.emptyState, componentId: 'empty-state' },
          React.createElement(MaterialIcons, {
            name: 'flight-takeoff',
            size: 64,
            color: state.theme.colors.textSecondary,
            componentId: 'empty-icon'
          }),
          React.createElement(Text, {
            style: [styles.emptyStateText, { color: state.theme.colors.textSecondary }],
            componentId: 'empty-text'
          }, 'No trips planned yet'),
          React.createElement(Text, {
            style: [styles.emptyStateSubtext, { color: state.theme.colors.textSecondary }],
            componentId: 'empty-subtext'
          }, 'Create your first trip to get started')
        ) : state.trips.map(function(trip) {
          return renderTripCard(
            trip, 
            state.theme, 
            function(selectedTrip) { handlers.openTripDetails(state, selectedTrip); },
            function(tripId) { handlers.deleteTrip(state, tripId); }
          );
        })
      ),
      renderTripDetailsModal(
        state.showTripDetails, 
        state.selectedTrip, 
        state.theme, 
        function() { handlers.closeTripDetails(state); }
      )
    );
  };
  // @end:HomeScreen

  // @section:AddTripScreen-state @depends:[ThemeContext]
  const useAddTripScreenState = function() {
    const themeContext = useTheme();
    const theme = themeContext.theme;
    
    const tripNameState = useState('');
    const tripName = tripNameState[0];
    const setTripName = tripNameState[1];
    
    const destinationState = useState('');
    const destination = destinationState[0];
    const setDestination = destinationState[1];
    
    const startDateState = useState('');
    const startDate = startDateState[0];
    const setStartDate = startDateState[1];
    
    const endDateState = useState('');
    const endDate = endDateState[0];
    const setEndDate = endDateState[1];
    
    const loadingState = useState(false);
    const loading = loadingState[0];
    const setLoading = loadingState[1];
    
    return {
      theme: theme,
      tripName: tripName,
      setTripName: setTripName,
      destination: destination,
      setDestination: setDestination,
      startDate: startDate,
      setStartDate: setStartDate,
      endDate: endDate,
      setEndDate: setEndDate,
      loading: loading,
      setLoading: setLoading
    };
  };
  // @end:AddTripScreen-state

  // @section:AddTripScreen-handlers @depends:[AddTripScreen-state]
  const addTripScreenHandlers = {
    createTrip: function(state) {
      if (!state.tripName.trim() || !state.destination.trim() || !state.startDate || !state.endDate) {
        const message = 'Please fill in all required fields';
        if (Platform.OS === 'web') {
          window.alert(message);
        } else {
          Alert.alert('Error', message);
        }
        return;
      }
      
      if (new Date(state.startDate) > new Date(state.endDate)) {
        const message = 'End date must be after start date';
        if (Platform.OS === 'web') {
          window.alert(message);
        } else {
          Alert.alert('Error', message);
        }
        return;
      }
      
      state.setLoading(true);
      
      setTimeout(function() {
        const newTrip = {
          id: Date.now().toString(),
          name: state.tripName.trim(),
          destination: state.destination.trim(),
          startDate: state.startDate,
          endDate: state.endDate,
          activities: []
        };
        
        state.setTripName('');
        state.setDestination('');
        state.setStartDate('');
        state.setEndDate('');
        state.setLoading(false);
        
        const message = 'Trip created successfully!';
        if (Platform.OS === 'web') {
          window.alert(message);
        } else {
          Alert.alert('Success', message);
        }
      }, 1000);
    }
  };
  // @end:AddTripScreen-handlers

  // @section:AddTripScreen-Form @depends:[styles]
  const renderAddTripForm = function(state, handlers) {
    return React.createElement(View, { style: styles.formContainer, componentId: 'add-trip-form' },
      React.createElement(View, { style: styles.inputGroup, componentId: 'input-group-name' },
        React.createElement(Text, {
          style: [styles.inputLabel, { color: state.theme.colors.textPrimary }],
          componentId: 'label-trip-name'
        }, 'Trip Name *'),
        React.createElement(TextInput, {
          style: [styles.textInput, { backgroundColor: state.theme.colors.card, borderColor: state.theme.colors.border, color: state.theme.colors.textPrimary }],
          value: state.tripName,
          onChangeText: state.setTripName,
          placeholder: 'Enter trip name',
          placeholderTextColor: state.theme.colors.textSecondary,
          componentId: 'input-trip-name'
        })
      ),
      React.createElement(View, { style: styles.inputGroup, componentId: 'input-group-destination' },
        React.createElement(Text, {
          style: [styles.inputLabel, { color: state.theme.colors.textPrimary }],
          componentId: 'label-destination'
        }, 'Destination *'),
        React.createElement(TextInput, {
          style: [styles.textInput, { backgroundColor: state.theme.colors.card, borderColor: state.theme.colors.border, color: state.theme.colors.textPrimary }],
          value: state.destination,
          onChangeText: state.setDestination,
          placeholder: 'Enter destination',
          placeholderTextColor: state.theme.colors.textSecondary,
          componentId: 'input-destination'
        })
      ),
      React.createElement(View, { style: styles.dateRow, componentId: 'date-row' },
        React.createElement(View, { style: styles.dateInputGroup, componentId: 'date-group-start' },
          React.createElement(Text, {
            style: [styles.inputLabel, { color: state.theme.colors.textPrimary }],
            componentId: 'label-start-date'
          }, 'Start Date *'),
          React.createElement(TextInput, {
            style: [styles.textInput, { backgroundColor: state.theme.colors.card, borderColor: state.theme.colors.border, color: state.theme.colors.textPrimary }],
            value: state.startDate,
            onChangeText: state.setStartDate,
            placeholder: 'YYYY-MM-DD',
            placeholderTextColor: state.theme.colors.textSecondary,
            componentId: 'input-start-date'
          })
        ),
        React.createElement(View, { style: styles.dateInputGroup, componentId: 'date-group-end' },
          React.createElement(Text, {
            style: [styles.inputLabel, { color: state.theme.colors.textPrimary }],
            componentId: 'label-end-date'
          }, 'End Date *'),
          React.createElement(TextInput, {
            style: [styles.textInput, { backgroundColor: state.theme.colors.card, borderColor: state.theme.colors.border, color: state.theme.colors.textPrimary }],
            value: state.endDate,
            onChangeText: state.setEndDate,
            placeholder: 'YYYY-MM-DD',
            placeholderTextColor: state.theme.colors.textSecondary,
            componentId: 'input-end-date'
          })
        )
      ),
      React.createElement(TouchableOpacity, {
        style: [styles.createButton, { backgroundColor: state.theme.colors.primary }],
        onPress: function() { handlers.createTrip(state); },
        disabled: state.loading,
        componentId: 'create-trip-button'
      },
        state.loading ? React.createElement(ActivityIndicator, {
          size: 'small',
          color: '#FFFFFF',
          componentId: 'create-loading'
        }) : React.createElement(Text, {
          style: styles.createButtonText,
          componentId: 'create-button-text'
        }, 'Create Trip')
      )
    );
  };
  // @end:AddTripScreen-Form

  // @section:AddTripScreen @depends:[AddTripScreen-state,AddTripScreen-handlers,AddTripScreen-Form,styles]
  const AddTripScreen = function() {
    const state = useAddTripScreenState();
    const handlers = addTripScreenHandlers;
    
    return React.createElement(KeyboardAvoidingView, {
      style: { flex: 1 },
      behavior: Platform.OS === 'ios' ? 'padding' : (Platform.OS === 'web' ? undefined : 'height'),
      componentId: 'add-trip-keyboard-avoiding'
    },
      React.createElement(View, {
        style: [styles.container, { backgroundColor: state.theme.colors.background }],
        componentId: 'add-trip-screen'
      },
        React.createElement(View, { style: styles.header, componentId: 'add-trip-header' },
          React.createElement(Text, {
            style: [styles.headerTitle, { color: state.theme.colors.textPrimary }],
            componentId: 'add-trip-title'
          }, 'Create New Trip'),
          React.createElement(Text, {
            style: [styles.headerSubtitle, { color: state.theme.colors.textSecondary }],
            componentId: 'add-trip-subtitle'
          }, 'Plan your next adventure')
        ),
        React.createElement(ScrollView, {
          style: styles.scrollView,
          contentContainerStyle: { paddingBottom: Platform.OS === 'web' ? 90 : 100 },
          keyboardShouldPersistTaps: 'handled',
          componentId: 'add-trip-scroll'
        },
          React.createElement(Image, {
            source: { uri: 'IMAGE:travel-planning-map-and-passport' },
            style: styles.addTripHeaderImage,
            componentId: 'add-trip-header-image'
          }),
          renderAddTripForm(state, handlers)
        )
      )
    );
  };
  // @end:AddTripScreen

  // @section:ActivitiesScreen-state @depends:[ThemeContext]
  const useActivitiesScreenState = function() {
    const themeContext = useTheme();
    const theme = themeContext.theme;
    
    const tripsState = useState([
      {
        id: '1',
        name: 'Paris Adventure',
        destination: 'Paris, France',
        startDate: '2024-03-15',
        endDate: '2024-03-22',
        activities: [
          { id: '1', name: 'Visit Eiffel Tower', date: '2024-03-15', time: '10:00', location: 'Champ de Mars', notes: 'Book tickets in advance' },
          { id: '2', name: 'Louvre Museum', date: '2024-03-16', time: '09:00', location: 'Rue de Rivoli', notes: 'See Mona Lisa' }
        ]
      }
    ]);
    const trips = tripsState[0];
    const setTrips = tripsState[1];
    
    const selectedTripIdState = useState('1');
    const selectedTripId = selectedTripIdState[0];
    const setSelectedTripId = selectedTripIdState[1];
    
    const showAddActivityState = useState(false);
    const showAddActivity = showAddActivityState[0];
    const setShowAddActivity = showAddActivityState[1];
    
    const activityNameState = useState('');
    const activityName = activityNameState[0];
    const setActivityName = activityNameState[1];
    
    const activityDateState = useState('');
    const activityDate = activityDateState[0];
    const setActivityDate = activityDateState[1];
    
    const activityTimeState = useState('');
    const activityTime = activityTimeState[0];
    const setActivityTime = activityTimeState[1];
    
    const activityLocationState = useState('');
    const activityLocation = activityLocationState[0];
    const setActivityLocation = activityLocationState[1];
    
    const activityNotesState = useState('');
    const activityNotes = activityNotesState[0];
    const setActivityNotes = activityNotesState[1];
    
    const selectedTrip = trips.find(function(trip) { return trip.id === selectedTripId; });
    
    return {
      theme: theme,
      trips: trips,
      setTrips: setTrips,
      selectedTripId: selectedTripId,
      setSelectedTripId: setSelectedTripId,
      selectedTrip: selectedTrip,
      showAddActivity: showAddActivity,
      setShowAddActivity: setShowAddActivity,
      activityName: activityName,
      setActivityName: setActivityName,
      activityDate: activityDate,
      setActivityDate: setActivityDate,
      activityTime: activityTime,
      setActivityTime: setActivityTime,
      activityLocation: activityLocation,
      setActivityLocation: setActivityLocation,
      activityNotes: activityNotes,
      setActivityNotes: setActivityNotes
    };
  };
  // @end:ActivitiesScreen-state

  // @section:ActivitiesScreen-handlers @depends:[ActivitiesScreen-state]
  const activitiesScreenHandlers = {
    addActivity: function(state) {
      if (!state.activityName.trim() || !state.activityDate || !state.activityTime || !state.activityLocation.trim()) {
        const message = 'Please fill in all required fields';
        if (Platform.OS === 'web') {
          window.alert(message);
        } else {
          Alert.alert('Error', message);
        }
        return;
      }
      
      const newActivity = {
        id: Date.now().toString(),
        name: state.activityName.trim(),
        date: state.activityDate,
        time: state.activityTime,
        location: state.activityLocation.trim(),
        notes: state.activityNotes.trim()
      };
      
      state.setTrips(function(prev) {
        return prev.map(function(trip) {
          if (trip.id === state.selectedTripId) {
            return {
              id: trip.id,
              name: trip.name,
              destination: trip.destination,
              startDate: trip.startDate,
              endDate: trip.endDate,
              activities: trip.activities.concat([newActivity])
            };
          }
          return trip;
        });
      });
      
      state.setActivityName('');
      state.setActivityDate('');
      state.setActivityTime('');
      state.setActivityLocation('');
      state.setActivityNotes('');
      state.setShowAddActivity(false);
      
      const message = 'Activity added successfully!';
      if (Platform.OS === 'web') {
        window.alert(message);
      } else {
        Alert.alert('Success', message);
      }
    },
    
    deleteActivity: function(state, activityId) {
      const confirmDelete = function() {
        state.setTrips(function(prev) {
          return prev.map(function(trip) {
            if (trip.id === state.selectedTripId) {
              return {
                id: trip.id,
                name: trip.name,
                destination: trip.destination,
                startDate: trip.startDate,
                endDate: trip.endDate,
                activities: trip.activities.filter(function(activity) { return activity.id !== activityId; })
              };
            }
            return trip;
          });
        });
      };
      
      if (Platform.OS === 'web') {
        if (window.confirm('Are you sure you want to delete this activity?')) {
          confirmDelete();
        }
      } else {
        Alert.alert('Delete Activity', 'Are you sure you want to delete this activity?', [
          { text: 'Cancel', style: 'cancel' },
          { text: 'Delete', style: 'destructive', onPress: confirmDelete }
        ]);
      }
    }
  };
  // @end:ActivitiesScreen-handlers

  // @section:ActivitiesScreen-AddActivityModal @depends:[styles]
  const renderAddActivityModal = function(visible, state, handlers) {
    return React.createElement(Modal, {
      visible: visible,
      animationType: 'slide',
      transparent: true,
      onRequestClose: function() { state.setShowAddActivity(false); },
      componentId: 'add-activity-modal'
    },
      React.createElement(KeyboardAvoidingView, {
        style: { flex: 1 },
        behavior: Platform.OS === 'ios' ? 'padding' : (Platform.OS === 'web' ? undefined : 'height'),
        componentId: 'add-activity-keyboard-avoiding'
      },
        React.createElement(View, { style: styles.modalOverlay, componentId: 'add-activity-overlay' },
          React.createElement(View, {
            style: [styles.modalContent, { backgroundColor: state.theme.colors.card }],
            componentId: 'add-activity-content'
          },
            React.createElement(View, { style: styles.modalHeader, componentId: 'add-activity-header' },
              React.createElement(Text, {
                style: [styles.modalTitle, { color: state.theme.colors.textPrimary }],
                componentId: 'add-activity-title'
              }, 'Add Activity'),
              React.createElement(TouchableOpacity, {
                style: styles.modalCloseButton,
                onPress: function() { state.setShowAddActivity(false); },
                componentId: 'add-activity-close'
              },
                React.createElement(MaterialIcons, {
                  name: 'close',
                  size: 24,
                  color: state.theme.colors.textPrimary,
                  componentId: 'add-activity-close-icon'
                })
              )
            ),
            React.createElement(ScrollView, {
              style: styles.modalScrollView,
              keyboardShouldPersistTaps: 'handled',
              componentId: 'add-activity-scroll'
            },
              React.createElement(View, { style: styles.inputGroup, componentId: 'activity-name-group' },
                React.createElement(Text, {
                  style: [styles.inputLabel, { color: state.theme.colors.textPrimary }],
                  componentId: 'activity-name-label'
                }, 'Activity Name *'),
                React.createElement(TextInput, {
                  style: [styles.textInput, { backgroundColor: state.theme.colors.background, borderColor: state.theme.colors.border, color: state.theme.colors.textPrimary }],
                  value: state.activityName,
                  onChangeText: state.setActivityName,
                  placeholder: 'Enter activity name',
                  placeholderTextColor: state.theme.colors.textSecondary,
                  componentId: 'activity-name-input'
                })
              ),
              React.createElement(View, { style: styles.dateRow, componentId: 'activity-date-time-row' },
                React.createElement(View, { style: styles.dateInputGroup, componentId: 'activity-date-group' },
                  React.createElement(Text, {
                    style: [styles.inputLabel, { color: state.theme.colors.textPrimary }],
                    componentId: 'activity-date-label'
                  }, 'Date *'),
                  React.createElement(TextInput, {
                    style: [styles.textInput, { backgroundColor: state.theme.colors.background, borderColor: state.theme.colors.border, color: state.theme.colors.textPrimary }],
                    value: state.activityDate,
                    onChangeText: state.setActivityDate,
                    placeholder: 'YYYY-MM-DD',
                    placeholderTextColor: state.theme.colors.textSecondary,
                    componentId: 'activity-date-input'
                  })
                ),
                React.createElement(View, { style: styles.dateInputGroup, componentId: 'activity-time-group' },
                  React.createElement(Text, {
                    style: [styles.inputLabel, { color: state.theme.colors.textPrimary }],
                    componentId: 'activity-time-label'
                  }, 'Time *'),
                  React.createElement(TextInput, {
                    style: [styles.textInput, { backgroundColor: state.theme.colors.background, borderColor: state.theme.colors.border, color: state.theme.colors.textPrimary }],
                    value: state.activityTime,
                    onChangeText: state.setActivityTime,
                    placeholder: 'HH:MM',
                    placeholderTextColor: state.theme.colors.textSecondary,
                    componentId: 'activity-time-input'
                  })
                )
              ),
              React.createElement(View, { style: styles.inputGroup, componentId: 'activity-location-group' },
                React.createElement(Text, {
                  style: [styles.inputLabel, { color: state.theme.colors.textPrimary }],
                  componentId: 'activity-location-label'
                }, 'Location *'),
                React.createElement(TextInput, {
                  style: [styles.textInput, { backgroundColor: state.theme.colors.background, borderColor: state.theme.colors.border, color: state.theme.colors.textPrimary }],
                  value: state.activityLocation,
                  onChangeText: state.setActivityLocation,
                  placeholder: 'Enter location',
                  placeholderTextColor: state.theme.colors.textSecondary,
                  componentId: 'activity-location-input'
                })
              ),
              React.createElement(View, { style: styles.inputGroup, componentId: 'activity-notes-group' },
                React.createElement(Text, {
                  style: [styles.inputLabel, { color: state.theme.colors.textPrimary }],
                  componentId: 'activity-notes-label'
                }, 'Notes'),
                React.createElement(TextInput, {
                  style: [styles.textInput, styles.textArea, { backgroundColor: state.theme.colors.background, borderColor: state.theme.colors.border, color: state.theme.colors.textPrimary }],
                  value: state.activityNotes,
                  onChangeText: state.setActivityNotes,
                  placeholder: 'Optional notes',
                  placeholderTextColor: state.theme.colors.textSecondary,
                  multiline: true,
                  numberOfLines: 3,
                  componentId: 'activity-notes-input'
                })
              ),
              React.createElement(TouchableOpacity, {
                style: [styles.createButton, { backgroundColor: state.theme.colors.primary }],
                onPress: function() { handlers.addActivity(state); },
                componentId: 'add-activity-submit'
              },
                React.createElement(Text, {
                  style: styles.createButtonText,
                  componentId: 'add-activity-submit-text'
                }, 'Add Activity')
              )
            )
          )
        )
      )
    );
  };
  // @end:ActivitiesScreen-AddActivityModal

  // @section:ActivitiesScreen @depends:[ActivitiesScreen-state,ActivitiesScreen-handlers,ActivitiesScreen-AddActivityModal,styles]
  const ActivitiesScreen = function() {
    const state = useActivitiesScreenState();
    const handlers = activitiesScreenHandlers;
    
    const activitiesByDate = {};
    if (state.selectedTrip && state.selectedTrip.activities) {
      state.selectedTrip.activities.forEach(function(activity) {
        if (!activitiesByDate[activity.date]) {
          activitiesByDate[activity.date] = [];
        }
        activitiesByDate[activity.date].push(activity);
      });
    }
    
    const dates = Object.keys(activitiesByDate).sort();
    
    return React.createElement(View, {
      style: [styles.container, { backgroundColor: state.theme.colors.background }],
      componentId: 'activities-screen'
    },
      React.createElement(View, { style: styles.header, componentId: 'activities-header' },
        React.createElement(Text, {
          style: [styles.headerTitle, { color: state.theme.colors.textPrimary }],
          componentId: 'activities-title'
        }, 'Activities'),
        React.createElement(Text, {
          style: [styles.headerSubtitle, { color: state.theme.colors.textSecondary }],
          componentId: 'activities-subtitle'
        }, state.selectedTrip ? state.selectedTrip.name : 'Select a trip to view activities')
      ),
      state.trips.length > 1 ? React.createElement(View, { style: styles.tripSelector, componentId: 'trip-selector' },
        React.createElement(ScrollView, {
          horizontal: true,
          showsHorizontalScrollIndicator: false,
          style: { flexGrow: 'initial' },
          contentContainerStyle: styles.tripSelectorContent,
          componentId: 'trip-selector-scroll'
        },
          state.trips.map(function(trip) {
            const isSelected = trip.id === state.selectedTripId;
            return React.createElement(TouchableOpacity, {
              key: trip.id,
              style: [
                styles.tripSelectorButton,
                { 
                  backgroundColor: isSelected ? state.theme.colors.primary : state.theme.colors.card,
                  borderColor: state.theme.colors.border
                }
              ],
              onPress: function() { state.setSelectedTripId(trip.id); },
              componentId: 'trip-selector-' + trip.id
            },
              React.createElement(Text, {
                style: [
                  styles.tripSelectorText,
                  { color: isSelected ? '#FFFFFF' : state.theme.colors.textPrimary }
                ],
                componentId: 'trip-selector-text-' + trip.id
              }, trip.name)
            );
          })
        )
      ) : null,
      React.createElement(ScrollView, {
        style: styles.scrollView,
        contentContainerStyle: { paddingBottom: Platform.OS === 'web' ? 90 : 100 },
        componentId: 'activities-scroll'
      },
        !state.selectedTrip || state.selectedTrip.activities.length === 0 ? React.createElement(View, { style: styles.emptyState, componentId: 'activities-empty' },
          React.createElement(MaterialIcons, {
            name: 'event-note',
            size: 64,
            color: state.theme.colors.textSecondary,
            componentId: 'activities-empty-icon'
          }),
          React.createElement(Text, {
            style: [styles.emptyStateText, { color: state.theme.colors.textSecondary }],
            componentId: 'activities-empty-text'
          }, 'No activities planned yet'),
          React.createElement(Text, {
            style: [styles.emptyStateSubtext, { color: state.theme.colors.textSecondary }],
            componentId: 'activities-empty-subtext'
          }, 'Add your first activity to get started')
        ) : dates.map(function(date) {
          return React.createElement(View, {
            key: date,
            style: styles.dayContainer,
            componentId: 'activities-day-' + date
          },
            React.createElement(Text, {
              style: [styles.dayTitle, { color: state.theme.colors.primary }],
              componentId: 'activities-day-title-' + date
            }, new Date(date).toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric' })),
            activitiesByDate[date].map(function(activity) {
              return React.createElement(View, {
                key: activity.id,
                style: [styles.activityCard, { backgroundColor: state.theme.colors.card, borderColor: state.theme.colors.border }],
                componentId: 'activity-item-' + activity.id
              },
                React.createElement(View, { style: styles.activityHeader, componentId: 'activity-item-header-' + activity.id },
                  React.createElement(View, { style: styles.activityMainInfo, componentId: 'activity-main-info-' + activity.id },
                    React.createElement(Text, {
                      style: [styles.activityTime, { color: state.theme.colors.primary }],
                      componentId: 'activity-item-time-' + activity.id
                    }, activity.time),
                    React.createElement(Text, {
                      style: [styles.activityName, { color: state.theme.colors.textPrimary }],
                      componentId: 'activity-item-name-' + activity.id
                    }, activity.name)
                  ),
                  React.createElement(TouchableOpacity, {
                    style: styles.deleteButton,
                    onPress: function() { handlers.deleteActivity(state, activity.id); },
                    componentId: 'activity-delete-' + activity.id
                  },
                    React.createElement(MaterialIcons, {
                      name: 'delete',
                      size: 18,
                      color: state.theme.colors.error,
                      componentId: 'activity-delete-icon-' + activity.id
                    })
                  )
                ),
                React.createElement(Text, {
                  style: [styles.activityLocation, { color: state.theme.colors.textSecondary }],
                  componentId: 'activity-item-location-' + activity.id
                }, activity.location),
                activity.notes ? React.createElement(Text, {
                  style: [styles.activityNotes, { color: state.theme.colors.textSecondary }],
                  componentId: 'activity-item-notes-' + activity.id
                }, activity.notes) : null
              );
            })
          );
        })
      ),
      React.createElement(TouchableOpacity, {
        style: [styles.fab, { backgroundColor: state.theme.colors.primary }],
        onPress: function() { state.setShowAddActivity(true); },
        componentId: 'activities-fab'
      },
        React.createElement(MaterialIcons, {
          name: 'add',
          size: 24,
          color: '#FFFFFF',
          componentId: 'activities-fab-icon'
        })
      ),
      renderAddActivityModal(state.showAddActivity, state, handlers)
    );
  };
  // @end:ActivitiesScreen

  // @section:SettingsScreen @depends:[ThemeContext,styles]
  const SettingsScreen = function() {
    const themeContext = useTheme();
    const theme = themeContext.theme;
    
    return React.createElement(View, {
      style: [styles.container, { backgroundColor: theme.colors.background }],
      componentId: 'settings-screen'
    },
      React.createElement(View, { style: styles.header, componentId: 'settings-header' },
        React.createElement(Text, {
          style: [styles.headerTitle, { color: theme.colors.textPrimary }],
          componentId: 'settings-title'
        }, 'Settings'),
        React.createElement(Text, {
          style: [styles.headerSubtitle, { color: theme.colors.textSecondary }],
          componentId: 'settings-subtitle'
        }, 'Customize your travel planning experience')
      ),
      React.createElement(ScrollView, {
        style: styles.scrollView,
        contentContainerStyle: { paddingBottom: Platform.OS === 'web' ? 90 : 100 },
        componentId: 'settings-scroll'
      },
        React.createElement(Image, {
          source: { uri: 'IMAGE:modern-app-settings-interface' },
          style: styles.settingsHeaderImage,
          componentId: 'settings-header-image'
        }),
        React.createElement(View, { style: styles.settingsSection, componentId: 'settings-section-app' },
          React.createElement(Text, {
            style: [styles.settingsSectionTitle, { color: theme.colors.textPrimary }],
            componentId: 'settings-app-title'
          }, 'App Information'),
          React.createElement(View, { style: [styles.settingsItem, { backgroundColor: theme.colors.card, borderColor: theme.colors.border }], componentId: 'settings-version' },
            React.createElement(MaterialIcons, {
              name: 'info',
              size: 20,
              color: theme.colors.textSecondary,
              componentId: 'settings-version-icon'
            }),
            React.createElement(View, { style: styles.settingsItemContent, componentId: 'settings-version-content' },
              React.createElement(Text, {
                style: [styles.settingsItemTitle, { color: theme.colors.textPrimary }],
                componentId: 'settings-version-title'
              }, 'Version'),
              React.createElement(Text, {
                style: [styles.settingsItemSubtitle, { color: theme.colors.textSecondary }],
                componentId: 'settings-version-subtitle'
              }, '1.0.0')
            )
          ),
          React.createElement(TouchableOpacity, {
            style: [styles.settingsItem, { backgroundColor: theme.colors.card, borderColor: theme.colors.border }],
            onPress: function() {
              const message = 'TravelPlan helps you organize and manage your travel itineraries in one place. Create trips, add daily activities, and keep all your travel details organized.';
              if (Platform.OS === 'web') {
                window.alert(message);
              } else {
                Alert.alert('About TravelPlan', message);
              }
            },
            componentId: 'settings-about'
          },
            React.createElement(MaterialIcons, {
              name: 'help',
              size: 20,
              color: theme.colors.textSecondary,
              componentId: 'settings-about-icon'
            }),
            React.createElement(View, { style: styles.settingsItemContent, componentId: 'settings-about-content' },
              React.createElement(Text, {
                style: [styles.settingsItemTitle, { color: theme.colors.textPrimary }],
                componentId: 'settings-about-title'
              }, 'About'),
              React.createElement(Text, {
                style: [styles.settingsItemSubtitle, { color: theme.colors.textSecondary }],
                componentId: 'settings-about-subtitle'
              }, 'Learn more about TravelPlan')
            ),
            React.createElement(MaterialIcons, {
              name: 'chevron-right',
              size: 20,
              color: theme.colors.textSecondary,
              componentId: 'settings-about-chevron'
            })
          )
        ),
        React.createElement(View, { style: styles.settingsSection, componentId: 'settings-section-appearance' },
          React.createElement(Text, {
            style: [styles.settingsSectionTitle, { color: theme.colors.textPrimary }],
            componentId: 'settings-appearance-title'
          }, 'Appearance'),
          React.createElement(TouchableOpacity, {
            style: [styles.settingsItem, { backgroundColor: theme.colors.card, borderColor: theme.colors.border }],
            onPress: themeContext.toggleDarkMode,
            componentId: 'settings-theme'
          },
            React.createElement(MaterialIcons, {
              name: themeContext.darkMode ? 'light-mode' : 'dark-mode',
              size: 20,
              color: theme.colors.textSecondary,
              componentId: 'settings-theme-icon'
            }),
            React.createElement(View, { style: styles.settingsItemContent, componentId: 'settings-theme-content' },
              React.createElement(Text, {
                style: [styles.settingsItemTitle, { color: theme.colors.textPrimary }],
                componentId: 'settings-theme-title'
              }, 'Dark Mode'),
              React.createElement(Text, {
                style: [styles.settingsItemSubtitle, { color: theme.colors.textSecondary }],
                componentId: 'settings-theme-subtitle'
              }, themeContext.darkMode ? 'Enabled' : 'Disabled')
            ),
            React.createElement(View, {
              style: [styles.toggle, { backgroundColor: themeContext.darkMode ? theme.colors.primary : theme.colors.border }],
              componentId: 'settings-theme-toggle'
            },
              React.createElement(View, {
                style: [styles.toggleButton, { 
                  backgroundColor: '#FFFFFF',
                  transform: [{ translateX: themeContext.darkMode ? 20 : 0 }]
                }],
                componentId: 'settings-theme-toggle-button'
              })
            )
          )
        )
      )
    );
  };
  // @end:SettingsScreen

  // @section:TabNavigator @depends:[HomeScreen,AddTripScreen,ActivitiesScreen,SettingsScreen,navigation-setup]
  const TabNavigator = function() {
    const themeContext = useTheme();
    const theme = themeContext.theme;
    
    return React.createElement(Tab.Navigator, {
      screenOptions: {
        headerShown: false,
        tabBarStyle: {
          position: 'absolute',
          bottom: 0,
          backgroundColor: theme.colors.card,
          borderTopColor: theme.colors.border,
          borderTopWidth: 1,
          paddingBottom: Platform.OS === 'ios' ? 20 : 10,
          height: Platform.OS === 'ios' ? 80 : 60
        },
        tabBarActiveTintColor: theme.colors.primary,
        tabBarInactiveTintColor: theme.colors.textSecondary,
        tabBarLabelStyle: {
          fontSize: 12,
          fontWeight: '500'
        }
      },
      componentId: 'tab-navigator'
    },
      React.createElement(Tab.Screen, {
        name: 'Trips',
        component: HomeScreen,
        options: {
          tabBarIcon: function(props) {
            return React.createElement(MaterialIcons, {
              name: 'flight-takeoff',
              size: 24,
              color: props.color,
              componentId: 'tab-trips-icon'
            });
          }
        },
        componentId: 'tab-trips'
      }),
      React.createElement(Tab.Screen, {
        name: 'Add Trip',
        component: AddTripScreen,
        options: {
          tabBarIcon: function(props) {
            return React.createElement(MaterialIcons, {
              name: 'add-location',
              size: 24,
              color: props.color,
              componentId: 'tab-add-trip-icon'
            });
          }
        },
        componentId: 'tab-add-trip'
      }),
      React.createElement(Tab.Screen, {
        name: 'Activities',
        component: ActivitiesScreen,
        options: {
          tabBarIcon: function(props) {
            return React.createElement(MaterialIcons, {
              name: 'event-note',
              size: 24,
              color: props.color,
              componentId: 'tab-activities-icon'
            });
          }
        },
        componentId: 'tab-activities'
      }),
      React.createElement(Tab.Screen, {
        name: 'Settings',
        component: SettingsScreen,
        options: {
          tabBarIcon: function(props) {
            return React.createElement(MaterialIcons, {
              name: 'settings',
              size: 24,
              color: props.color,
              componentId: 'tab-settings-icon'
            });
          }
        },
        componentId: 'tab-settings'
      })
    );
  };
  // @end:TabNavigator

  // @section:styles @depends:[theme]
  const styles = StyleSheet.create({
    container: {
      flex: 1
    },
    header: {
      paddingHorizontal: 20,
      paddingTop: Platform.OS === 'ios' ? 50 : 30,
      paddingBottom: 20
    },
    headerTitle: {
      fontSize: 28,
      fontWeight: 'bold',
      marginBottom: 4
    },
    headerSubtitle: {
      fontSize: 16,
      lineHeight: 22
    },
    scrollView: {
      flex: 1,
      paddingHorizontal: 20
    },
    tripCard: {
      borderRadius: 16,
      marginBottom: 16,
      borderWidth: 1,
      overflow: 'hidden',
      shadowColor: '#000',
      shadowOffset: { width: 0, height: 2 },
      shadowOpacity: 0.1,
      shadowRadius: 8,
      elevation: 3
    },
    tripCardImage: {
      width: '100%',
      height: 120,
      backgroundColor: '#F1F5F9'
    },
    tripCardContent: {
      padding: 16
    },
    tripCardHeader: {
      flexDirection: 'row',
      justifyContent: 'space-between',
      alignItems: 'flex-start',
      marginBottom: 12
    },
    tripCardTitleContainer: {
      flex: 1,
      marginRight: 12
    },
    tripCardTitle: {
      fontSize: 18,
      fontWeight: '600',
      marginBottom: 4
    },
    tripCardDestination: {
      fontSize: 14,
      lineHeight: 20
    },
    deleteButton: {
      padding: 4
    },
    tripCardDetails: {
      flexDirection: 'row',
      alignItems: 'center',
      gap: 16
    },
    tripCardDetailItem: {
      flexDirection: 'row',
      alignItems: 'center',
      gap: 6
    },
    tripCardDetailText: {
      fontSize: 14
    },
    modalOverlay: {
      flex: 1,
      backgroundColor: 'rgba(0, 0, 0, 0.5)',
      justifyContent: 'center',
      alignItems: 'center',
      padding: 20
    },
    modalContent: {
      width: '100%',
      maxWidth: 400,
      maxHeight: '80%',
      borderRadius: 16,
      overflow: 'hidden'
    },
    modalHeader: {
      flexDirection: 'row',
      justifyContent: 'space-between',
      alignItems: 'center',
      padding: 20,
      borderBottomWidth: 1,
      borderBottomColor: '#E2E8F0'
    },
    modalTitle: {
      fontSize: 20,
      fontWeight: '600'
    },
    modalCloseButton: {
      padding: 4
    },
    modalScrollView: {
      flex: 1,
      padding: 20
    },
    modalTripImage: {
      width: '100%',
      height: 150,
      borderRadius: 12,
      marginBottom: 16,
      backgroundColor: '#F1F5F9'
    },
    modalDestination: {
      fontSize: 16,
      fontWeight: '500',
      marginBottom: 8
    },
    modalDateRange: {
      fontSize: 14,
      marginBottom: 20
    },
    modalActivitiesContainer: {
      gap: 16
    },
    modalSectionTitle: {
      fontSize: 18,
      fontWeight: '600',
      marginBottom: 12
    },
    dayContainer: {
      marginBottom: 20
    },
    dayTitle: {
      fontSize: 16,
      fontWeight: '600',
      marginBottom: 12
    },
    activityCard: {
      borderRadius: 12,
      borderWidth: 1,
      padding: 16,
      marginBottom: 12
    },
    activityHeader: {
      flexDirection: 'row',
      justifyContent: 'space-between',
      alignItems: 'flex-start',
      marginBottom: 8
    },
    activityMainInfo: {
      flex: 1,
      marginRight: 12
    },
    activityTime: {
      fontSize: 14,
      fontWeight: '600',
      marginBottom: 4
    },
    activityName: {
      fontSize: 16,
      fontWeight: '500',
      marginBottom: 4
    },
    activityLocation: {
      fontSize: 14,
      marginBottom: 8
    },
    activityNotes: {
      fontSize: 14,
      fontStyle: 'italic',
      lineHeight: 20
    },
    emptyState: {
      alignItems: 'center',
      justifyContent: 'center',
      paddingVertical: 60,
      paddingHorizontal: 20
    },
    emptyStateText: {
      fontSize: 18,
      fontWeight: '500',
      marginTop: 16,
      marginBottom: 8,
      textAlign: 'center'
    },
    emptyStateSubtext: {
      fontSize: 14,
      textAlign: 'center',
      lineHeight: 20
    },
    addTripHeaderImage: {
      width: '100%',
      height: 180,
      borderRadius: 16,
      marginBottom: 24,
      backgroundColor: '#F1F5F9'
    },
    formContainer: {
      gap: 20
    },
    inputGroup: {
      gap: 8
    },
    inputLabel: {
      fontSize: 16,
      fontWeight: '500'
    },
    textInput: {
      borderWidth: 1,
      borderRadius: 12,
      paddingHorizontal: 16,
      paddingVertical: 12,
      fontSize: 16
    },
    textArea: {
      height: 80,
      textAlignVertical: 'top',
      paddingTop: 12
    },
    dateRow: {
      flexDirection: 'row',
      gap: 12
    },
    dateInputGroup: {
      flex: 1,
      gap: 8
    },
    createButton: {
      borderRadius: 12,
      paddingVertical: 16,
      alignItems: 'center',
      justifyContent: 'center',
      marginTop: 10
    },
    createButtonText: {
      color: '#FFFFFF',
      fontSize: 16,
      fontWeight: '600'
    },
    tripSelector: {
      paddingHorizontal: 20,
      marginBottom: 20
    },
    tripSelectorContent: {
      paddingVertical: 8,
      gap: 12
    },
    tripSelectorButton: {
      borderRadius: 20,
      paddingHorizontal: 16,
      paddingVertical: 8,
      borderWidth: 1
    },
    tripSelectorText: {
      fontSize: 14,
      fontWeight: '500'
    },
    fab: {
      position: 'absolute',
      bottom: Platform.OS === 'web' ? 110 : 120,
      right: 20,
      width: 56,
      height: 56,
      borderRadius: 28,
      alignItems: 'center',
      justifyContent: 'center',
      shadowColor: '#000',
      shadowOffset: { width: 0, height: 4 },
      shadowOpacity: 0.3,
      shadowRadius: 8,
      elevation: 8
    },
    settingsHeaderImage: {
      width: '100%',
      height: 150,
      borderRadius: 16,
      marginBottom: 24,
      backgroundColor: '#F1F5F9'
    },
    settingsSection: {
      marginBottom: 32
    },
    settingsSectionTitle: {
      fontSize: 18,
      fontWeight: '600',
      marginBottom: 12,
      paddingHorizontal: 4
    },
    settingsItem: {
      flexDirection: 'row',
      alignItems: 'center',
      padding: 16,
      borderRadius: 12,
      borderWidth: 1,
      marginBottom: 8,
      gap: 12
    },
    settingsItemContent: {
      flex: 1
    },
    settingsItemTitle: {
      fontSize: 16,
      fontWeight: '500',
      marginBottom: 2
    },
    settingsItemSubtitle: {
      fontSize: 14
    },
    toggle: {
      width: 44,
      height: 24,
      borderRadius: 12,
      padding: 2,
      justifyContent: 'center'
    },
    toggleButton: {
      width: 20,
      height: 20,
      borderRadius: 10
    }
  });
  // @end:styles

  // @section:return @depends:[ThemeProvider,TabNavigator]
  return React.createElement(ThemeProvider, null,
    React.createElement(View, { style: { flex: 1, width: '100%', height: '100%' } },
      React.createElement(StatusBar, { barStyle: 'dark-content' }),
      React.createElement(TabNavigator)
    )
  );
  // @end:return
};
return ComponentFunction;